/*
**  PROJEKAT:   PRP - Programiranje repozitorijuma podataka
**              PRIMER: Turnir
**  DATOTEKA:   09_spec_upr_Clan.sql
**  OPIS:       Kreiranje spec procedura za entitet CLAN.
**
**              spec.upr_InsertClan → Insert CLAN + KORISNIK + specijalizacija
**              spec.upr_UpdateClan → Update sa promenom uloge i spec. podatka
**              spec.upr_DeleteClan → Delete restrict (SPI)
**
**              Sve procedure:
**                - imaju WITH ENCRYPTION (enkapsulacija impl sloja)
**                - koriste SET XACT_ABORT ON (automatski ROLLBACK kod
**                  kritičnih grešaka koje TRY-CATCH ne hvata)
**                - određuju @ProcName sa QUOTENAME (dinamički naziv za log)
**                - čitaju poruke grešaka iz impl.tblErrorCatalog
**                - koriste impl.uprLogError za upis u log (DRY princip)
**                - koriste THROW umesto RAISERROR
**                - VPI i SPI provere su IZVAN transakcije — samo čisti
**                  DML upiti su unutar BEGIN TRY / BEGIN TRANSACTION
**                - u CATCH bloku čuvaju ERROR_NUMBER/MESSAGE odmah u
**                  lokalne promenljive (pre bilo kog drugog poziva)
**                - koriste IF XACT_STATE() <> 0 ROLLBACK
**
**  DATUM:      15.03.2026.
**  AUTORI:     Tijana Milosavljević 2022/0009 i Strahinja Mitov 2022/0022
**  MENTORI:    Prof. dr Saša D. Lazarević i Kristina S. Jovanović
*/

USE [turnir];
GO

-- =====================================================
-- 1. spec.upr_InsertClan
--    Javna procedura za unos novog člana.
--    Kreira zapise u tblClan, tblKorisnik i jednoj
--    od specijalizovanih tabela (tblIgrac, tblModerator
--    ili tblAdministrator) u jednoj transakciji.
--    VPI provere (iznad transakcije):
--      - Ime mora biti neprazno (ErrorCode 1001)
--      - Prezime mora biti neprazno (ErrorCode 1002)
--      - Ako je KorisnickoIme prosleđeno, Lozinka mora biti neprazna (ErrorCode 1004)
--        (KorisnickoIme je opciono — član može biti dodat bez korisničkog naloga)
--      - Uloga mora biti: Igrac, Moderator ili Admin (ErrorCode 1005)
--    SPI provere (iznad transakcije):
--      - KorisnickoIme mora biti jedinstveno (ErrorCode 2001)
--      - Moderator mora imati BrojSertifikata (ErrorCode 2002)
--      - Admin mora imati BrojUgovora (ErrorCode 2003)
--    Po uspešnom unosu vraća @NoviId = Id novog člana
--    (SCOPE_IDENTITY() — bezbedan u višekorisničkom okruženju).
--    Javna procedura: spec sloj (spec → impl).
-- =====================================================
CREATE OR ALTER PROCEDURE spec.upr_InsertClan(
    @Ime               NVARCHAR(50),
    @Prezime           NVARCHAR(50),
    @BrojTelefona      NVARCHAR(50),
    @KorisnickoIme     NVARCHAR(50),
    @Lozinka           NVARCHAR(50),
    @Uloga             NVARCHAR(20),
    @SpecificniPodatak NVARCHAR(100) = NULL,
    @NoviId            INT OUTPUT)
WITH ENCRYPTION
AS
BEGIN

    SET XACT_ABORT ON;
    SET NOCOUNT ON;

    DECLARE @ProcName NVARCHAR(256) =
        QUOTENAME(OBJECT_SCHEMA_NAME(@@PROCID)) + N'.' +
        QUOTENAME(OBJECT_NAME(@@PROCID));

    DECLARE @Msg          NVARCHAR(400);
    DECLARE @SqlThrowCode INT;

    -- -----------------------------------------------
    -- VPI: Ime mora biti neprazno (ErrorCode 1001)
    -- -----------------------------------------------
    IF @Ime IS NULL OR LTRIM(RTRIM(@Ime)) = N''
    BEGIN
        SELECT @Msg = ErrorMessage, @SqlThrowCode = SqlThrowCode
        FROM impl.tblErrorCatalog WHERE ErrorCode = 1001;
        EXEC impl.uprLogError @ErrorNumber = 1001, @ErrorMessage = @Msg, @ProcedureName = @ProcName;
        THROW @SqlThrowCode, @Msg, 1;
    END;

    -- -----------------------------------------------
    -- VPI: Prezime mora biti neprazno (ErrorCode 1002)
    -- -----------------------------------------------
    IF @Prezime IS NULL OR LTRIM(RTRIM(@Prezime)) = N''
    BEGIN
        SELECT @Msg = ErrorMessage, @SqlThrowCode = SqlThrowCode
        FROM impl.tblErrorCatalog WHERE ErrorCode = 1002;
        EXEC impl.uprLogError @ErrorNumber = 1002, @ErrorMessage = @Msg, @ProcedureName = @ProcName;
        THROW @SqlThrowCode, @Msg, 1;
    END;

    -- -----------------------------------------------
    -- VPI: KorisnickoIme i Lozinka — proveravaju se
    -- samo ako je prosleđeno korisničko ime (nije NULL).
    -- Član može biti dodat bez korisničkog naloga.
    -- Ako je KorisnickoIme prosleđeno, Lozinka mora
    -- biti neprazna (ErrorCode 1004).
    -- -----------------------------------------------
    IF @KorisnickoIme IS NOT NULL AND LTRIM(RTRIM(@KorisnickoIme)) <> N''
    BEGIN
        IF @Lozinka IS NULL OR LTRIM(RTRIM(@Lozinka)) = N''
        BEGIN
            SELECT @Msg = ErrorMessage, @SqlThrowCode = SqlThrowCode
            FROM impl.tblErrorCatalog WHERE ErrorCode = 1004;
            EXEC impl.uprLogError @ErrorNumber = 1004, @ErrorMessage = @Msg, @ProcedureName = @ProcName;
            THROW @SqlThrowCode, @Msg, 1;
        END;
    END;

    -- -----------------------------------------------
    -- VPI: Uloga mora biti: Igrac, Moderator ili Admin
    -- (ErrorCode 1005)
    -- -----------------------------------------------
    IF @Uloga NOT IN (N'Igrac', N'Moderator', N'Admin')
    BEGIN
        SELECT @Msg = ErrorMessage, @SqlThrowCode = SqlThrowCode
        FROM impl.tblErrorCatalog WHERE ErrorCode = 1005;
        EXEC impl.uprLogError @ErrorNumber = 1005, @ErrorMessage = @Msg, @ProcedureName = @ProcName;
        THROW @SqlThrowCode, @Msg, 1;
    END;

    -- -----------------------------------------------
    -- SPI: KorisnickoIme mora biti jedinstveno (ErrorCode 2001)
    -- Provera se vrši samo ako je korisničko ime prosleđeno.
    -- -----------------------------------------------
    IF @KorisnickoIme IS NOT NULL AND LTRIM(RTRIM(@KorisnickoIme)) <> N''
       AND EXISTS (SELECT 1 FROM impl.tblKorisnik WHERE Korisnicko_ime = @KorisnickoIme)
    BEGIN
        SELECT @Msg = ErrorMessage, @SqlThrowCode = SqlThrowCode
        FROM impl.tblErrorCatalog WHERE ErrorCode = 2001;
        EXEC impl.uprLogError @ErrorNumber = 2001, @ErrorMessage = @Msg, @ProcedureName = @ProcName;
        THROW @SqlThrowCode, @Msg, 1;
    END;

    -- -----------------------------------------------
    -- SPI: Moderator mora imati BrojSertifikata (ErrorCode 2002)
    -- SpecificniPodatak se koristi kao BrojSertifikata
    -- kada je uloga Moderator.
    -- -----------------------------------------------
    IF @Uloga = N'Moderator'
       AND (@SpecificniPodatak IS NULL OR LTRIM(RTRIM(@SpecificniPodatak)) = N'')
    BEGIN
        SELECT @Msg = ErrorMessage, @SqlThrowCode = SqlThrowCode
        FROM impl.tblErrorCatalog WHERE ErrorCode = 2002;
        EXEC impl.uprLogError @ErrorNumber = 2002, @ErrorMessage = @Msg, @ProcedureName = @ProcName;
        THROW @SqlThrowCode, @Msg, 1;
    END;

    -- -----------------------------------------------
    -- SPI: Admin mora imati BrojUgovora (ErrorCode 2003)
    -- SpecificniPodatak se koristi kao BrojUgovora
    -- kada je uloga Admin.
    -- -----------------------------------------------
    IF @Uloga = N'Admin'
       AND (@SpecificniPodatak IS NULL OR LTRIM(RTRIM(@SpecificniPodatak)) = N'')
    BEGIN
        SELECT @Msg = ErrorMessage, @SqlThrowCode = SqlThrowCode
        FROM impl.tblErrorCatalog WHERE ErrorCode = 2003;
        EXEC impl.uprLogError @ErrorNumber = 2003, @ErrorMessage = @Msg, @ProcedureName = @ProcName;
        THROW @SqlThrowCode, @Msg, 1;
    END;

    -- -----------------------------------------------
    -- Unos člana, naloga i specijalizacije u jednoj
    -- transakciji — sve ili ništa.
    -- SCOPE_IDENTITY() vraća Id novog reda u trenutnoj
    -- sesiji — bezbedan u višekorisničkom okruženju.
    -- INSERT sa SELECT WHERE uslov: elegantno rešenje
    -- za uslovni INSERT bez IF blokova unutar transakcije.
    -- -----------------------------------------------
    BEGIN TRY
        BEGIN TRANSACTION;

            INSERT INTO impl.tblClan (Ime, Prezime, Broj_telefona, Datum_uclanjenja)
            VALUES (@Ime, @Prezime, @BrojTelefona, GETDATE());

            SET @NoviId = SCOPE_IDENTITY();

            -- INSERT u tblKorisnik samo ako je korisničko ime prosleđeno
            -- (član može biti dodat bez korisničkog naloga)
            INSERT INTO impl.tblKorisnik (Id_clana, Korisnicko_ime, Lozinka, Uloga)
            SELECT @NoviId, @KorisnickoIme, @Lozinka, @Uloga
            WHERE @KorisnickoIme IS NOT NULL AND LTRIM(RTRIM(@KorisnickoIme)) <> N'';

            INSERT INTO impl.tblIgrac (Id_clana, Rang, Ostvareni_poeni)
            SELECT @NoviId, N'Bronza', 0
            WHERE @Uloga = N'Igrac';             

            INSERT INTO impl.tblModerator (Id_clana, Broj_sertifikata)
            SELECT @NoviId, @SpecificniPodatak
            WHERE @Uloga = N'Moderator';

            INSERT INTO impl.tblAdministrator (Id_clana, Broj_ugovora)
            SELECT @NoviId, @SpecificniPodatak
            WHERE @Uloga = N'Admin';

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH

        DECLARE @ErrNum INT           = ERROR_NUMBER();
        DECLARE @ErrMsg NVARCHAR(400) = ERROR_MESSAGE();
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        EXEC impl.uprLogError @ErrorNumber = @ErrNum, @ErrorMessage = @ErrMsg, @ProcedureName = @ProcName;
        THROW;
    END CATCH;
END;
GO

-- =====================================================
-- 2. spec.upr_UpdateClan
--    Javna procedura za izmenu podataka člana.
--    Podržava promenu uloge: ako se uloga menja,
--    briše staru specijalizaciju i kreira novu.
--    Ako se uloga ne menja, ažurira spec. podatak
--    (BrojSertifikata ili BrojUgovora) ako je prosleđen.
--    Lozinka: ako je prosleđena neprazna → menja se;
--             ako je NULL ili prazna → ostaje stara.
--    VPI provere (iznad transakcije):
--      - Ime mora biti neprazno (ErrorCode 1006)
--      - Uloga mora biti ispravna (ErrorCode 1005)
--    SPI provere (iznad transakcije):
--      - Član mora postojati (ErrorCode 2004)
--      - Igrač sa učešćima ne može promeniti ulogu (ErrorCode 2005)
--      - Moderator koji vodi turnire ne može promeniti ulogu (ErrorCode 2006)
--    Javna procedura: spec sloj (spec → impl).
-- =====================================================
CREATE OR ALTER PROCEDURE spec.upr_UpdateClan(
    @IdClana           INT,
    @Ime               NVARCHAR(50),
    @Prezime           NVARCHAR(50),
    @BrojTelefona      NVARCHAR(50),
    @KorisnickoIme     NVARCHAR(50),
    @Lozinka           NVARCHAR(50),
    @NovaUloga         NVARCHAR(20),
    @SpecificniPodatak NVARCHAR(100) = NULL)
WITH ENCRYPTION
AS
BEGIN
    SET XACT_ABORT ON;
    SET NOCOUNT ON;

    DECLARE @ProcName2 NVARCHAR(256) =
        QUOTENAME(OBJECT_SCHEMA_NAME(@@PROCID)) + N'.' +
        QUOTENAME(OBJECT_NAME(@@PROCID));
    DECLARE @Msg2          NVARCHAR(400);
    DECLARE @SqlThrowCode2 INT;

    -- -----------------------------------------------
    -- SPI: Član mora postojati (ErrorCode 2004)
    -- -----------------------------------------------
    IF NOT EXISTS (SELECT 1 FROM impl.tblClan WHERE Id = @IdClana)
    BEGIN
        SELECT @Msg2 = ErrorMessage, @SqlThrowCode2 = SqlThrowCode
        FROM impl.tblErrorCatalog WHERE ErrorCode = 2004;
        EXEC impl.uprLogError @ErrorNumber = 2004, @ErrorMessage = @Msg2, @ProcedureName = @ProcName2;
        THROW @SqlThrowCode2, @Msg2, 1;
    END;

    -- -----------------------------------------------
    -- VPI: Ime mora biti neprazno (ErrorCode 1006)
    -- -----------------------------------------------
    IF @Ime IS NULL OR LTRIM(RTRIM(@Ime)) = N''
    BEGIN
        SELECT @Msg2 = ErrorMessage, @SqlThrowCode2 = SqlThrowCode
        FROM impl.tblErrorCatalog WHERE ErrorCode = 1006;
        EXEC impl.uprLogError @ErrorNumber = 1006, @ErrorMessage = @Msg2, @ProcedureName = @ProcName2;
        THROW @SqlThrowCode2, @Msg2, 1;
    END;

    -- -----------------------------------------------
    -- VPI: Uloga mora biti ispravna (ErrorCode 1005)
    -- -----------------------------------------------
    IF @NovaUloga NOT IN (N'Igrac', N'Moderator', N'Admin')
    BEGIN
        SELECT @Msg2 = ErrorMessage, @SqlThrowCode2 = SqlThrowCode
        FROM impl.tblErrorCatalog WHERE ErrorCode = 1005;
        EXEC impl.uprLogError @ErrorNumber = 1005, @ErrorMessage = @Msg2, @ProcedureName = @ProcName2;
        THROW @SqlThrowCode2, @Msg2, 1;
    END;

    -- -----------------------------------------------
    -- Učitavanje stare uloge — potrebno za odluku
    -- da li se menja specijalizacija i za SPI provere.
    -- -----------------------------------------------
    -- Učitavanje stare uloge — čita se iz tblKorisnik ako član ima nalog,
    -- a ako nema nalog, određuje se iz specijalizovane tabele direktno.
    DECLARE @StaraUloga NVARCHAR(20);
    SELECT @StaraUloga = Uloga
    FROM impl.tblKorisnik
    WHERE Id_clana = @IdClana;

    IF @StaraUloga IS NULL
    BEGIN
        IF EXISTS (SELECT 1 FROM impl.tblIgrac         WHERE Id_clana = @IdClana) SET @StaraUloga = N'Igrac';
        IF EXISTS (SELECT 1 FROM impl.tblModerator     WHERE Id_clana = @IdClana) SET @StaraUloga = N'Moderator';
        IF EXISTS (SELECT 1 FROM impl.tblAdministrator WHERE Id_clana = @IdClana) SET @StaraUloga = N'Admin';
    END;

    -- -----------------------------------------------
    -- SPI: Promena uloge je dozvoljena samo ako
    -- član nema aktivnih veza u bazi.
    -- Igrač ne može promeniti ulogu ako ima
    -- evidentirana učešća (ErrorCode 2005).
    -- Moderator ne može promeniti ulogu ako vodi
    -- turnire (ErrorCode 2006).
    -- -----------------------------------------------
    IF ISNULL(@StaraUloga, N'') <> @NovaUloga
    BEGIN
        IF @StaraUloga = N'Igrac'
           AND EXISTS (SELECT 1 FROM impl.tblUcesce WHERE Id_igraca = @IdClana)
        BEGIN
            SELECT @Msg2 = ErrorMessage, @SqlThrowCode2 = SqlThrowCode
            FROM impl.tblErrorCatalog WHERE ErrorCode = 2005;
            EXEC impl.uprLogError @ErrorNumber = 2005, @ErrorMessage = @Msg2, @ProcedureName = @ProcName2;
            THROW @SqlThrowCode2, @Msg2, 1;
        END;

        IF @StaraUloga = N'Moderator'
           AND EXISTS (SELECT 1 FROM impl.tblTurnir WHERE Id_moderatora = @IdClana)
        BEGIN
            SELECT @Msg2 = ErrorMessage, @SqlThrowCode2 = SqlThrowCode
            FROM impl.tblErrorCatalog WHERE ErrorCode = 2006;
            EXEC impl.uprLogError @ErrorNumber = 2006, @ErrorMessage = @Msg2, @ProcedureName = @ProcName2;
            THROW @SqlThrowCode2, @Msg2, 1;
        END;
    END;

    -- -----------------------------------------------
    -- Određivanje šta treba uraditi sa specijalizacijom.
    -- Sve odluke se donose VAN transakcije — unutar
    -- transakcije su samo čisti DML upiti.
    -- BIT zastavice eliminišu IF blokove u transakciji.
    -- -----------------------------------------------
    DECLARE @MenjaUlogu        BIT = CASE WHEN ISNULL(@StaraUloga,N'') <> @NovaUloga THEN 1 ELSE 0 END;

    DECLARE @BrisatiIgraca     BIT = CASE WHEN @MenjaUlogu=1 AND @StaraUloga=N'Igrac'     THEN 1 ELSE 0 END;
    DECLARE @BrisatiModeratora BIT = CASE WHEN @MenjaUlogu=1 AND @StaraUloga=N'Moderator' THEN 1 ELSE 0 END;
    DECLARE @BrisatiAdmina     BIT = CASE WHEN @MenjaUlogu=1 AND @StaraUloga=N'Admin'     THEN 1 ELSE 0 END;

    DECLARE @DodatiIgraca      BIT = CASE WHEN @MenjaUlogu=1 AND @NovaUloga=N'Igrac'      THEN 1 ELSE 0 END;
    DECLARE @DodatiModeratora  BIT = CASE WHEN @MenjaUlogu=1 AND @NovaUloga=N'Moderator'  THEN 1 ELSE 0 END;
    DECLARE @DodatiAdmina      BIT = CASE WHEN @MenjaUlogu=1 AND @NovaUloga=N'Admin'      THEN 1 ELSE 0 END;

    DECLARE @AzuriratiMod      BIT = CASE WHEN @MenjaUlogu=0 AND @NovaUloga=N'Moderator'
                                           AND @SpecificniPodatak IS NOT NULL              THEN 1 ELSE 0 END;
    DECLARE @AzuriratiAdm      BIT = CASE WHEN @MenjaUlogu=0 AND @NovaUloga=N'Admin'
                                           AND @SpecificniPodatak IS NOT NULL              THEN 1 ELSE 0 END;

    DECLARE @NovaLozinka NVARCHAR(50) =
        CASE WHEN LTRIM(RTRIM(ISNULL(@Lozinka, N''))) <> N''
             THEN @Lozinka
             ELSE (SELECT Lozinka FROM impl.tblKorisnik WHERE Id_clana = @IdClana)
        END;

    -- -----------------------------------------------
    -- Izmena u jednoj transakciji — sve ili ništa.
    -- Redosled: UPDATE baznih podataka → UPDATE naloga
    -- → brisanje stare specijalizacije → kreiranje nove
    -- → ažuriranje spec. podatka ako uloga nije menjana.
    -- -----------------------------------------------
    BEGIN TRY
        BEGIN TRANSACTION;

            UPDATE impl.tblClan
            SET Ime           = @Ime,
                Prezime       = @Prezime,
                Broj_telefona = @BrojTelefona
            WHERE Id = @IdClana;

            IF EXISTS (SELECT 1 FROM impl.tblKorisnik WHERE Id_clana = @IdClana)
            BEGIN
                UPDATE impl.tblKorisnik
                SET Korisnicko_ime = @KorisnickoIme,
                    Lozinka        = @NovaLozinka,
                    Uloga          = @NovaUloga
                WHERE Id_clana = @IdClana;
            END
            ELSE IF @KorisnickoIme IS NOT NULL AND LTRIM(RTRIM(@KorisnickoIme)) <> N''
            BEGIN
                INSERT INTO impl.tblKorisnik (Id_clana, Korisnicko_ime, Lozinka, Uloga)
                VALUES (@IdClana, @KorisnickoIme, @NovaLozinka, @NovaUloga);
            END;

            DELETE FROM impl.tblIgrac         WHERE Id_clana = @IdClana AND @BrisatiIgraca     = 1;
            DELETE FROM impl.tblModerator     WHERE Id_clana = @IdClana AND @BrisatiModeratora = 1;
            DELETE FROM impl.tblAdministrator WHERE Id_clana = @IdClana AND @BrisatiAdmina     = 1;

            INSERT INTO impl.tblIgrac (Id_clana, Rang, Ostvareni_poeni)
            SELECT @IdClana, N'Bronza', 0
            WHERE @DodatiIgraca = 1;          

            INSERT INTO impl.tblModerator (Id_clana, Broj_sertifikata)
            SELECT @IdClana, @SpecificniPodatak
            WHERE @DodatiModeratora = 1;

            INSERT INTO impl.tblAdministrator (Id_clana, Broj_ugovora)
            SELECT @IdClana, @SpecificniPodatak
            WHERE @DodatiAdmina = 1;

            UPDATE impl.tblModerator
            SET Broj_sertifikata = @SpecificniPodatak
            WHERE Id_clana = @IdClana AND @AzuriratiMod = 1;

            UPDATE impl.tblAdministrator
            SET Broj_ugovora = @SpecificniPodatak
            WHERE Id_clana = @IdClana AND @AzuriratiAdm = 1;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        DECLARE @ErrNum2 INT           = ERROR_NUMBER();
        DECLARE @ErrMsg2 NVARCHAR(400) = ERROR_MESSAGE();
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        EXEC impl.uprLogError @ErrorNumber = @ErrNum2, @ErrorMessage = @ErrMsg2, @ProcedureName = @ProcName2;
        THROW;
    END CATCH;
END;
GO

-- =====================================================
-- 3. spec.upr_DeleteClan
--    Javna procedura za brisanje člana.
--    Briše sve zapise vezane za člana u ispravnom
--    redosledu (specijalizacija → nalog → clan).
--    SPI provere (iznad transakcije):
--      - Član mora postojati (ErrorCode 2004)
--      - Igrač sa učešćima ne može biti obrisan (ErrorCode 2007)
--      - Moderator koji vodi turnire ne može biti obrisan (ErrorCode 2008)
--    Napomena: tblIgrac i tblModerator imaju ON DELETE
--    CASCADE prema tblClan, ali se ovde briše eksplicitno
--    radi jasnoće i konzistentnosti sa ostalim DELETE
--    procedurama u projektu.
--    Javna procedura: spec sloj (spec → impl).
-- =====================================================
CREATE OR ALTER PROCEDURE spec.upr_DeleteClan(@IdClana INT)
WITH ENCRYPTION
AS
BEGIN
    SET XACT_ABORT ON;
    SET NOCOUNT ON;

    DECLARE @ProcName3 NVARCHAR(256) =
        QUOTENAME(OBJECT_SCHEMA_NAME(@@PROCID)) + N'.' +
        QUOTENAME(OBJECT_NAME(@@PROCID));
    DECLARE @Msg3          NVARCHAR(400);
    DECLARE @SqlThrowCode3 INT;

    -- -----------------------------------------------
    -- SPI: Član mora postojati (ErrorCode 2004)
    -- -----------------------------------------------
    IF NOT EXISTS (SELECT 1 FROM impl.tblClan WHERE Id = @IdClana)
    BEGIN
        SELECT @Msg3 = ErrorMessage, @SqlThrowCode3 = SqlThrowCode
        FROM impl.tblErrorCatalog WHERE ErrorCode = 2004;
        EXEC impl.uprLogError @ErrorNumber = 2004, @ErrorMessage = @Msg3, @ProcedureName = @ProcName3;
        THROW @SqlThrowCode3, @Msg3, 1;
    END;

    -- -----------------------------------------------
    -- SPI: Igrač sa učešćima ne može biti obrisan
    -- (ErrorCode 2007) — restrict varijanata brisanja.
    -- Učešća su evidencija rezultata i ne smeju se
    -- gubiti brisanjem igrača.
    -- -----------------------------------------------
    IF EXISTS (SELECT 1 FROM impl.tblUcesce WHERE Id_igraca = @IdClana)
    BEGIN
        SELECT @Msg3 = ErrorMessage, @SqlThrowCode3 = SqlThrowCode
        FROM impl.tblErrorCatalog WHERE ErrorCode = 2007;
        EXEC impl.uprLogError @ErrorNumber = 2007, @ErrorMessage = @Msg3, @ProcedureName = @ProcName3;
        THROW @SqlThrowCode3, @Msg3, 1;
    END;

    -- -----------------------------------------------
    -- SPI: Moderator koji vodi turnire ne može biti
    -- obrisan (ErrorCode 2008) — restrict varijanata.
    -- Svaki turnir mora imati moderatora.
    -- -----------------------------------------------
    IF EXISTS (SELECT 1 FROM impl.tblTurnir WHERE Id_moderatora = @IdClana)
    BEGIN
        SELECT @Msg3 = ErrorMessage, @SqlThrowCode3 = SqlThrowCode
        FROM impl.tblErrorCatalog WHERE ErrorCode = 2008;
        EXEC impl.uprLogError @ErrorNumber = 2008, @ErrorMessage = @Msg3, @ProcedureName = @ProcName3;
        THROW @SqlThrowCode3, @Msg3, 1;
    END;

    -- -----------------------------------------------
    -- Brisanje u ispravnom redosledu zbog FK veza.
    -- Redosled: specijalizacija → nalog → clan.
    -- Sve u jednoj transakciji — sve ili ništa.
    -- -----------------------------------------------
    BEGIN TRY
        BEGIN TRANSACTION;

            DELETE FROM impl.tblIgrac         WHERE Id_clana = @IdClana;
            DELETE FROM impl.tblModerator     WHERE Id_clana = @IdClana;
            DELETE FROM impl.tblAdministrator WHERE Id_clana = @IdClana;
            DELETE FROM impl.tblKorisnik      WHERE Id_clana = @IdClana;
            DELETE FROM impl.tblClan          WHERE Id       = @IdClana;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        DECLARE @ErrNum3 INT           = ERROR_NUMBER();
        DECLARE @ErrMsg3 NVARCHAR(400) = ERROR_MESSAGE();
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        EXEC impl.uprLogError @ErrorNumber = @ErrNum3, @ErrorMessage = @ErrMsg3, @ProcedureName = @ProcName3;
        THROW;
    END CATCH;
END;
GO

PRINT '------------------------------------------------------------------';
PRINT N'  spec procedure za Clan su kreirane - ' + FORMAT(GETDATE(), '', 'sr-latn-RS');
PRINT '------------------------------------------------------------------';
GO
