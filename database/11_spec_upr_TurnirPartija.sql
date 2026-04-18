/*
**  PROJEKAT:   PRP - Programiranje repozitorijuma podataka
**              PRIMER: Turnir
**  DATOTEKA:   11_spec_upr_TurnirPartija.sql
**  OPIS:       Kreiranje spec procedura za entitete TURNIR i PARTIJA.
**
**              spec.upr_InsertTurnir        → Insert TURNIR (VPI + SPI restrict)
**              spec.upr_UpdateTurnir        → Update TURNIR + resetovanje partija/učešća
**              spec.upr_DeleteTurnir        → Delete TURNIR kaskadno (Partija, Ucesce)
**              spec.upr_InsertPartija       → Insert PARTIJA + auto ažuriranje Ucesce
**              spec.upr_ProveriKorisnika    → Prijava korisnika (VPI)
**              spec.upr_VratiDetaljeTurnira → 2 result seta: turnir + partije
**
**              Sve procedure:
**                - imaju WITH ENCRYPTION (enkapsulacija impl sloja)
**                - koriste SET XACT_ABORT ON (automatski ROLLBACK kod
**                  kritičnih grešaka koje TRY-CATCH ne hvata)
**                - određuju @ProcNameT sa QUOTENAME (dinamički naziv za log)
**                - čitaju poruke grešaka iz impl.tblErrorCatalog (bez
**                  hardkodovanih tekstova — centralizovano upravljanje)
**                - koriste impl.uprLogError za upis u log (DRY princip)
**                - koriste THROW umesto RAISERROR
**                - u CATCH bloku čuvaju ERROR_NUMBER/MESSAGE odmah u
**                  lokalne promenljive (pre bilo kog drugog poziva)
**                - koriste IF XACT_STATE() <> 0 ROLLBACK za bezbedan
**                  ROLLBACK tamo gde postoji transakcija
**
**  DATUM:      15.03.2026.
**  AUTORI:     Tijana Milosavljević 2022/0009 i Strahinja Mitov 2022/0022
**  MENTORI:    Prof. dr Saša D. Lazarević i Kristina S. Jovanović
*/

USE [turnir];
GO

-- =====================================================
-- 1. spec.upr_InsertTurnir
--    Javna procedura za unos novog turnira.
--    Vrsta: Insert TURNIR.
--    VPI provere (iznad transakcije):
--      - Naziv mora biti neprazan (ErrorCode 5001)
--      - NagradniFond mora biti > 0 (ErrorCode 5002)
--    SPI provere (iznad transakcije):
--      - Navedena igra mora postojati (ErrorCode 6001)
--      - Navedeni moderator mora postojati (ErrorCode 6002)
--    Po uspešnom unosu vraća @NoviId = Id novog turnira
--    (SCOPE_IDENTITY() — bezbedan u višekorisničkom okruženju).
--    Javna procedura: spec sloj (spec → impl).
-- =====================================================
CREATE OR ALTER PROCEDURE spec.upr_InsertTurnir(
    @Naziv        NVARCHAR(100),
    @NagradniFond DECIMAL(10,2),
    @Datum        DATETIME,
    @IdIgre       INT,
    @IdModeratora INT,
    @NoviId       INT OUTPUT)
WITH ENCRYPTION
AS
BEGIN
    SET XACT_ABORT ON;
    SET NOCOUNT ON;

    DECLARE @ProcNameT NVARCHAR(256) =
        QUOTENAME(OBJECT_SCHEMA_NAME(@@PROCID)) + N'.' +
        QUOTENAME(OBJECT_NAME(@@PROCID));

    DECLARE @MsgT          NVARCHAR(400);
    DECLARE @SqlThrowCodeT INT;

    IF @Naziv IS NULL OR LTRIM(RTRIM(@Naziv)) = N''
    BEGIN
        SELECT @MsgT = ErrorMessage, @SqlThrowCodeT = SqlThrowCode
        FROM impl.tblErrorCatalog WHERE ErrorCode = 5001;
        EXEC impl.uprLogError @ErrorNumber = 5001, @ErrorMessage = @MsgT, @ProcedureName = @ProcNameT;
        THROW @SqlThrowCodeT, @MsgT, 1;
    END;

    IF @NagradniFond IS NULL OR @NagradniFond <= 0
    BEGIN
        SELECT @MsgT = ErrorMessage, @SqlThrowCodeT = SqlThrowCode
        FROM impl.tblErrorCatalog WHERE ErrorCode = 5002;
        EXEC impl.uprLogError @ErrorNumber = 5002, @ErrorMessage = @MsgT, @ProcedureName = @ProcNameT;
        THROW @SqlThrowCodeT, @MsgT, 1;
    END;

    IF NOT EXISTS (SELECT 1 FROM impl.tblIgra WHERE Id = @IdIgre)
    BEGIN
        SELECT @MsgT = ErrorMessage, @SqlThrowCodeT = SqlThrowCode
        FROM impl.tblErrorCatalog WHERE ErrorCode = 6001;
        EXEC impl.uprLogError @ErrorNumber = 6001, @ErrorMessage = @MsgT, @ProcedureName = @ProcNameT;
        THROW @SqlThrowCodeT, @MsgT, 1;
    END;

    IF NOT EXISTS (SELECT 1 FROM impl.tblModerator WHERE Id_clana = @IdModeratora)
    BEGIN
        SELECT @MsgT = ErrorMessage, @SqlThrowCodeT = SqlThrowCode
        FROM impl.tblErrorCatalog WHERE ErrorCode = 6002;
        EXEC impl.uprLogError @ErrorNumber = 6002, @ErrorMessage = @MsgT, @ProcedureName = @ProcNameT;
        THROW @SqlThrowCodeT, @MsgT, 1;
    END;

    BEGIN TRY
        INSERT INTO impl.tblTurnir
            (Naziv, Nagradni_fond, Datum_odrzavanja, Id_igre, Id_moderatora)
        VALUES
            (@Naziv, @NagradniFond, @Datum, @IdIgre, @IdModeratora);

        SET @NoviId = SCOPE_IDENTITY();
    END TRY
    BEGIN CATCH

        DECLARE @ErrNum1 INT           = ERROR_NUMBER();
        DECLARE @ErrMsg1 NVARCHAR(400) = ERROR_MESSAGE();
        EXEC impl.uprLogError
            @ErrorNumber   = @ErrNum1,
            @ErrorMessage  = @ErrMsg1,
            @ProcedureName = @ProcNameT;
        THROW;
    END CATCH;
END;
GO

-- =====================================================
-- 2. spec.upr_UpdateTurnir
--    Javna procedura za izmenu podataka turnira.
--    Pored izmene osnovnih podataka, automatski briše
--    sve partije i učešća vezana za taj turnir —
--    korisnik mora da ih unese iznova (resetovanje).
--    VPI provere (iznad transakcije):
--      - NagradniFond mora biti > 0 (ErrorCode 5002)
--    SPI provere (iznad transakcije):
--      - Turnir mora postojati (ErrorCode 6003)
--    Transakcija obuhvata UPDATE + DELETE partija +
--    DELETE učešća — sve ili ništa.
--    Javna procedura: spec sloj (spec → impl).
-- =====================================================
CREATE OR ALTER PROCEDURE spec.upr_UpdateTurnir(
    @Id           INT,
    @Naziv        NVARCHAR(100),
    @NagradniFond DECIMAL(10,2),
    @Datum        DATETIME,
    @IdIgre       INT,
    @IdModeratora INT)
WITH ENCRYPTION
AS
BEGIN
    SET XACT_ABORT ON;
    SET NOCOUNT ON;

    DECLARE @ProcNameT NVARCHAR(256) =
        QUOTENAME(OBJECT_SCHEMA_NAME(@@PROCID)) + N'.' +
        QUOTENAME(OBJECT_NAME(@@PROCID));

    DECLARE @MsgT          NVARCHAR(400);
    DECLARE @SqlThrowCodeT INT;

    IF NOT EXISTS (SELECT 1 FROM impl.tblTurnir WHERE Id = @Id)
    BEGIN
        SELECT @MsgT = ErrorMessage, @SqlThrowCodeT = SqlThrowCode
        FROM impl.tblErrorCatalog WHERE ErrorCode = 6003;
        EXEC impl.uprLogError @ErrorNumber = 6003, @ErrorMessage = @MsgT, @ProcedureName = @ProcNameT;
        THROW @SqlThrowCodeT, @MsgT, 1;
    END;

    IF @NagradniFond <= 0
    BEGIN
        SELECT @MsgT = ErrorMessage, @SqlThrowCodeT = SqlThrowCode
        FROM impl.tblErrorCatalog WHERE ErrorCode = 5002;
        EXEC impl.uprLogError @ErrorNumber = 5002, @ErrorMessage = @MsgT, @ProcedureName = @ProcNameT;
        THROW @SqlThrowCodeT, @MsgT, 1;
    END;

    BEGIN TRY
        BEGIN TRANSACTION;

            UPDATE impl.tblTurnir
            SET Naziv            = @Naziv,
                Nagradni_fond    = @NagradniFond,
                Datum_odrzavanja = @Datum,
                Id_igre          = @IdIgre,
                Id_moderatora    = @IdModeratora
            WHERE Id = @Id;

            DELETE FROM impl.tblPartija WHERE Id_turnira = @Id;
            DELETE FROM impl.tblUcesce  WHERE Id_turnira = @Id;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        DECLARE @ErrNum2 INT           = ERROR_NUMBER();
        DECLARE @ErrMsg2 NVARCHAR(400) = ERROR_MESSAGE();
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        EXEC impl.uprLogError
            @ErrorNumber   = @ErrNum2,
            @ErrorMessage  = @ErrMsg2,
            @ProcedureName = @ProcNameT;
        THROW;
    END CATCH;
END;
GO

-- =====================================================
-- 3. spec.upr_DeleteTurnir
--    Javna procedura za brisanje turnira.
--    Eksplicitno briše učešća i partije pre brisanja
--    turnira (kaskadni redosled zbog FK ograničenja).
--    SPI provere (iznad transakcije):
--      - Turnir mora postojati (ErrorCode 6007)
--    Napomena: tblPartija i tblUcesce imaju ON DELETE
--    CASCADE na FK prema tblTurnir, ali se ovde briše
--    eksplicitno radi jasnoće i konzistentnosti sa
--    ostalim DELETE procedurama.
--    Javna procedura: spec sloj (spec → impl).
-- =====================================================
CREATE OR ALTER PROCEDURE spec.upr_DeleteTurnir(@Id INT)
WITH ENCRYPTION
AS
BEGIN
    SET XACT_ABORT ON;
    SET NOCOUNT ON;

    DECLARE @ProcNameT NVARCHAR(256) =
        QUOTENAME(OBJECT_SCHEMA_NAME(@@PROCID)) + N'.' +
        QUOTENAME(OBJECT_NAME(@@PROCID));

    DECLARE @MsgT          NVARCHAR(400);
    DECLARE @SqlThrowCodeT INT;

    IF NOT EXISTS (SELECT 1 FROM impl.tblTurnir WHERE Id = @Id)
    BEGIN
        SELECT @MsgT = ErrorMessage, @SqlThrowCodeT = SqlThrowCode
        FROM impl.tblErrorCatalog WHERE ErrorCode = 6007;
        EXEC impl.uprLogError @ErrorNumber = 6007, @ErrorMessage = @MsgT, @ProcedureName = @ProcNameT;
        THROW @SqlThrowCodeT, @MsgT, 1;
    END;

    BEGIN TRY
        BEGIN TRANSACTION;

            DELETE FROM impl.tblUcesce  WHERE Id_turnira = @Id;
            DELETE FROM impl.tblPartija WHERE Id_turnira = @Id;
            DELETE FROM impl.tblTurnir  WHERE Id         = @Id;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        DECLARE @ErrNum3 INT           = ERROR_NUMBER();
        DECLARE @ErrMsg3 NVARCHAR(400) = ERROR_MESSAGE();
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        EXEC impl.uprLogError
            @ErrorNumber   = @ErrNum3,
            @ErrorMessage  = @ErrMsg3,
            @ProcedureName = @ProcNameT;
        THROW;
    END CATCH;
END;
GO

-- =====================================================
-- 4. spec.upr_InsertPartija
--    Javna procedura za unos jedne partije na turniru.
--    Pored unosa partije, automatski ažurira tabelu
--    tblUcesce (VPI: Recalculate) — ako učešće već
--    postoji, ažurira ukupne poene i plasman; ako ne
--    postoji, kreira novi red.
--    VPI provere (iznad transakcije):
--      - Trajanje mora biti > 0 (ErrorCode 5003)
--      - Igrač 1 i Igrač 2 moraju biti različiti (ErrorCode 5004)
--    SPI provere (iznad transakcije):
--      - Turnir mora postojati (ErrorCode 6004)
--      - Igrač 1 mora postojati (ErrorCode 6005)
--      - Igrač 2 mora postojati (ErrorCode 6006)
--    Plasman se određuje automatski:
--      Pobednik → igrač sa više ili jednakim poenima
--      Gubitnik → igrač sa manje poena
--    Javna procedura: spec sloj (spec → impl).
-- =====================================================
CREATE OR ALTER PROCEDURE spec.upr_InsertPartija(
    @IdTurnira INT,
    @RedniBroj INT,
    @Trajanje  DECIMAL(10,2),
    @IdIgraca1 INT,
    @IdIgraca2 INT,
    @Poeni1    DECIMAL(10,2),
    @Poeni2    DECIMAL(10,2))
WITH ENCRYPTION
AS
BEGIN
    SET XACT_ABORT ON;
    SET NOCOUNT ON;

    DECLARE @ProcNameT NVARCHAR(256) =
        QUOTENAME(OBJECT_SCHEMA_NAME(@@PROCID)) + N'.' +
        QUOTENAME(OBJECT_NAME(@@PROCID));

    DECLARE @MsgT          NVARCHAR(400);
    DECLARE @SqlThrowCodeT INT;

    IF @Trajanje <= 0
    BEGIN
        SELECT @MsgT = ErrorMessage, @SqlThrowCodeT = SqlThrowCode
        FROM impl.tblErrorCatalog WHERE ErrorCode = 5003;
        EXEC impl.uprLogError @ErrorNumber = 5003, @ErrorMessage = @MsgT, @ProcedureName = @ProcNameT;
        THROW @SqlThrowCodeT, @MsgT, 1;
    END;

    IF @IdIgraca1 = @IdIgraca2
    BEGIN
        SELECT @MsgT = ErrorMessage, @SqlThrowCodeT = SqlThrowCode
        FROM impl.tblErrorCatalog WHERE ErrorCode = 5004;
        EXEC impl.uprLogError @ErrorNumber = 5004, @ErrorMessage = @MsgT, @ProcedureName = @ProcNameT;
        THROW @SqlThrowCodeT, @MsgT, 1;
    END;

    IF NOT EXISTS (SELECT 1 FROM impl.tblTurnir WHERE Id = @IdTurnira)
    BEGIN
        SELECT @MsgT = ErrorMessage, @SqlThrowCodeT = SqlThrowCode
        FROM impl.tblErrorCatalog WHERE ErrorCode = 6004;
        EXEC impl.uprLogError @ErrorNumber = 6004, @ErrorMessage = @MsgT, @ProcedureName = @ProcNameT;
        THROW @SqlThrowCodeT, @MsgT, 1;
    END;

    IF NOT EXISTS (SELECT 1 FROM impl.tblIgrac WHERE Id_clana = @IdIgraca1)
    BEGIN
        SELECT @MsgT = ErrorMessage, @SqlThrowCodeT = SqlThrowCode
        FROM impl.tblErrorCatalog WHERE ErrorCode = 6005;
        EXEC impl.uprLogError @ErrorNumber = 6005, @ErrorMessage = @MsgT, @ProcedureName = @ProcNameT;
        THROW @SqlThrowCodeT, @MsgT, 1;
    END;

    IF NOT EXISTS (SELECT 1 FROM impl.tblIgrac WHERE Id_clana = @IdIgraca2)
    BEGIN
        SELECT @MsgT = ErrorMessage, @SqlThrowCodeT = SqlThrowCode
        FROM impl.tblErrorCatalog WHERE ErrorCode = 6006;
        EXEC impl.uprLogError @ErrorNumber = 6006, @ErrorMessage = @MsgT, @ProcedureName = @ProcNameT;
        THROW @SqlThrowCodeT, @MsgT, 1;
    END;

    DECLARE @PostojiUcesce1 BIT = CASE
        WHEN EXISTS (SELECT 1 FROM impl.tblUcesce
                     WHERE Id_turnira = @IdTurnira AND Id_igraca = @IdIgraca1)
        THEN 1 ELSE 0 END;

    DECLARE @PostojiUcesce2 BIT = CASE
        WHEN EXISTS (SELECT 1 FROM impl.tblUcesce
                     WHERE Id_turnira = @IdTurnira AND Id_igraca = @IdIgraca2)
        THEN 1 ELSE 0 END;

    DECLARE @Plasman1 NVARCHAR(20) = CASE WHEN @Poeni1 >= @Poeni2 THEN N'Pobednik' ELSE N'Gubitnik' END;
    DECLARE @Plasman2 NVARCHAR(20) = CASE WHEN @Poeni2 >  @Poeni1 THEN N'Pobednik' ELSE N'Gubitnik' END;

    BEGIN TRY
        BEGIN TRANSACTION;

            INSERT INTO impl.tblPartija
                (Redni_broj, Id_turnira, Trajanje, Igrac1, Igrac2, Poeni_igrac1, Poeni_igrac2)
            VALUES
                (@RedniBroj, @IdTurnira, @Trajanje, @IdIgraca1, @IdIgraca2, @Poeni1, @Poeni2);

            UPDATE impl.tblUcesce
            SET Ukupan_broj_poena = (
                    SELECT ISNULL(SUM(v.p), 0) FROM (
                        SELECT Poeni_igrac1 AS p FROM impl.tblPartija
                        WHERE Id_turnira = @IdTurnira AND Igrac1 = @IdIgraca1
                        UNION ALL
                        SELECT Poeni_igrac2 FROM impl.tblPartija
                        WHERE Id_turnira = @IdTurnira AND Igrac2 = @IdIgraca1
                    ) AS v
                ),
                Plasman = @Plasman1
            WHERE Id_turnira = @IdTurnira AND Id_igraca = @IdIgraca1
              AND @PostojiUcesce1 = 1;

            INSERT INTO impl.tblUcesce (Id_turnira, Id_igraca, Ukupan_broj_poena, Plasman)
            SELECT @IdTurnira, @IdIgraca1, @Poeni1, @Plasman1
            WHERE @PostojiUcesce1 = 0;

            UPDATE impl.tblUcesce
            SET Ukupan_broj_poena = (
                    SELECT ISNULL(SUM(v.p), 0) FROM (
                        SELECT Poeni_igrac1 AS p FROM impl.tblPartija
                        WHERE Id_turnira = @IdTurnira AND Igrac1 = @IdIgraca2
                        UNION ALL
                        SELECT Poeni_igrac2 FROM impl.tblPartija
                        WHERE Id_turnira = @IdTurnira AND Igrac2 = @IdIgraca2
                    ) AS v
                ),
                Plasman = @Plasman2
            WHERE Id_turnira = @IdTurnira AND Id_igraca = @IdIgraca2
              AND @PostojiUcesce2 = 1;

            INSERT INTO impl.tblUcesce (Id_turnira, Id_igraca, Ukupan_broj_poena, Plasman)
            SELECT @IdTurnira, @IdIgraca2, @Poeni2, @Plasman2
            WHERE @PostojiUcesce2 = 0;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        DECLARE @ErrNum4 INT           = ERROR_NUMBER();
        DECLARE @ErrMsg4 NVARCHAR(400) = ERROR_MESSAGE();
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        EXEC impl.uprLogError
            @ErrorNumber   = @ErrNum4,
            @ErrorMessage  = @ErrMsg4,
            @ProcedureName = @ProcNameT;
        THROW;
    END CATCH;
END;
GO

-- =====================================================
-- 5. spec.upr_ProveriKorisnika
--    Javna procedura za proveru kredencijala korisnika
--    pri prijavi na aplikaciju.
--    VPI provere (iznad BEGIN TRY):
--      - Korisničko ime i lozinka moraju biti neprazni
--        (ErrorCode 5005)
--    Vraća jedan red sa podacima korisnika ako
--    kredencijali odgovaraju, ili prazan skup ako ne.
--    Aplikacija na osnovu broja redova u result setu
--    određuje da li je prijava uspešna.
--    Napomena: nema eksplicitne greške za pogrešnu
--    lozinku — samo 0 redova (sprečava enumeration
--    napade).
--    Javna procedura: spec sloj (spec → impl).
-- =====================================================
CREATE OR ALTER PROCEDURE spec.upr_ProveriKorisnika(
    @KorisnickoIme NVARCHAR(50),
    @Lozinka       NVARCHAR(50))
WITH ENCRYPTION
AS
BEGIN
    SET XACT_ABORT ON;
    SET NOCOUNT ON;

    DECLARE @ProcNameT NVARCHAR(256) =
        QUOTENAME(OBJECT_SCHEMA_NAME(@@PROCID)) + N'.' +
        QUOTENAME(OBJECT_NAME(@@PROCID));

    DECLARE @MsgT          NVARCHAR(400);
    DECLARE @SqlThrowCodeT INT;

    IF @KorisnickoIme IS NULL OR LTRIM(RTRIM(@KorisnickoIme)) = N''
       OR @Lozinka IS NULL OR LTRIM(RTRIM(@Lozinka)) = N''
    BEGIN
        SELECT @MsgT = ErrorMessage, @SqlThrowCodeT = SqlThrowCode
        FROM impl.tblErrorCatalog WHERE ErrorCode = 5005;
        EXEC impl.uprLogError @ErrorNumber = 5005, @ErrorMessage = @MsgT, @ProcedureName = @ProcNameT;
        THROW @SqlThrowCodeT, @MsgT, 1;
    END;

    BEGIN TRY
        SELECT
            k.Id_clana,
            k.Korisnicko_ime,
            k.Uloga,
            c.Ime,
            c.Prezime
        FROM impl.tblKorisnik AS k
        INNER JOIN impl.tblClan AS c ON c.Id = k.Id_clana
        WHERE k.Korisnicko_ime = @KorisnickoIme
          AND k.Lozinka        = @Lozinka;
    END TRY
    BEGIN CATCH
        DECLARE @ErrNum5 INT           = ERROR_NUMBER();
        DECLARE @ErrMsg5 NVARCHAR(400) = ERROR_MESSAGE();
        EXEC impl.uprLogError
            @ErrorNumber   = @ErrNum5,
            @ErrorMessage  = @ErrMsg5,
            @ProcedureName = @ProcNameT;
        THROW;
    END CATCH;
END;
GO

-- =====================================================
-- 6. spec.upr_VratiDetaljeTurnira
--    Javna procedura za učitavanje detalja turnira.
--    Vraća 2 result seta:
--      (1) Podaci o turniru — iz spec.vw_TURNIRI
--          (naziv, nagradni fond, datum, igra, moderator)
--      (2) Partije turnira — iz impl.tblPartija
--          sa imenima igrača (JOIN sa impl.tblClan)
--          sortirane po rednom broju
--    SPI provere (iznad BEGIN TRY):
--      - Turnir mora postojati (ErrorCode 6008)
--    Javna procedura: spec sloj (spec → impl).
-- =====================================================
CREATE OR ALTER PROCEDURE spec.upr_VratiDetaljeTurnira(@IdTurnira INT)
WITH ENCRYPTION
AS
BEGIN
    SET XACT_ABORT ON;
    SET NOCOUNT ON;

    DECLARE @ProcNameT NVARCHAR(256) =
        QUOTENAME(OBJECT_SCHEMA_NAME(@@PROCID)) + N'.' +
        QUOTENAME(OBJECT_NAME(@@PROCID));

    DECLARE @MsgT          NVARCHAR(400);
    DECLARE @SqlThrowCodeT INT;

    IF NOT EXISTS (SELECT 1 FROM impl.tblTurnir WHERE Id = @IdTurnira)
    BEGIN
        SELECT @MsgT = ErrorMessage, @SqlThrowCodeT = SqlThrowCode
        FROM impl.tblErrorCatalog WHERE ErrorCode = 6008;
        EXEC impl.uprLogError @ErrorNumber = 6008, @ErrorMessage = @MsgT, @ProcedureName = @ProcNameT;
        THROW @SqlThrowCodeT, @MsgT, 1;
    END;

    BEGIN TRY
  
        SELECT
            t.[Id],
            t.[Naziv],
            t.[NagradniFond],
            t.[DatumOdrzavanja],
            t.[NazivIgre],
            t.[IdIgre],
            t.[IdModeratora],
            t.[Moderator]
        FROM spec.vw_TURNIRI AS t
        WHERE t.Id = @IdTurnira;

        SELECT
            p.Redni_broj,
            p.Trajanje,
            p.Igrac1,
            c1.Ime + N' ' + c1.Prezime AS ImeIgraca1,
            p.Poeni_igrac1,
            p.Igrac2,
            c2.Ime + N' ' + c2.Prezime AS ImeIgraca2,
            p.Poeni_igrac2
        FROM impl.tblPartija AS p
        INNER JOIN impl.tblClan AS c1 ON c1.Id = p.Igrac1
        INNER JOIN impl.tblClan AS c2 ON c2.Id = p.Igrac2
        WHERE p.Id_turnira = @IdTurnira
        ORDER BY p.Redni_broj;
    END TRY
    BEGIN CATCH
        DECLARE @ErrNum6 INT           = ERROR_NUMBER();
        DECLARE @ErrMsg6 NVARCHAR(400) = ERROR_MESSAGE();
        EXEC impl.uprLogError
            @ErrorNumber   = @ErrNum6,
            @ErrorMessage  = @ErrMsg6,
            @ProcedureName = @ProcNameT;
        THROW;
    END CATCH;
END;
GO

-- =====================================================
-- TESTOVI
-- =====================================================

PRINT N'Test: Detalji turnira Id=1';
EXEC spec.upr_VratiDetaljeTurnira @IdTurnira = 1;
GO

PRINT N'Test: Greška — turnir ne postoji';
BEGIN TRY
    EXEC spec.upr_VratiDetaljeTurnira @IdTurnira = 999;
END TRY
BEGIN CATCH
    PRINT N'  Greška (SQL:' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

PRINT '------------------------------------------------------------------';
PRINT N'  spec procedure za Turnir/Partiju su kreirane - '
    + FORMAT(GETDATE(), '', 'sr-latn-RS');
PRINT '------------------------------------------------------------------';
GO
