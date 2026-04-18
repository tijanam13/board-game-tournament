/*
**  PROJEKAT:   PRP - Programiranje repozitorijuma podataka
**              PRIMER: Turnir
**  DATOTEKA:   09b_spec_upr_VratiPodatke.sql
**  OPIS:       Kreiranje spec procedura za čitanje podataka i
**              evidentiranje učešća.
**
**              spec.upr_ProveriAktivnost       → proverava da li član ima aktivnosti
**              spec.upr_VratiSpecifikaciju     → vraća spec. podatak po ulozi člana
**              spec.upr_VratiKorisnikaPoClanu  → vraća nalog po Id člana
**              spec.upr_VratiIgrace            → lista svih igrača sa detaljima
**              spec.upr_VratiProfilIgraca      → 2 result seta: profil + učešća
**              spec.upr_VratiStatistikuIgraca  → statistika igrača
**              spec.upr_VratiModeratoreListu   → lista svih moderatora sa detaljima
**              spec.upr_VratiDetaljeModeratora → detalji jednog moderatora
**              spec.upr_VratiAdmineListu       → lista svih administratora sa detaljima
**              spec.upr_VratiTurnireZaModeratora → turniri po moderatoru
**              spec.upr_EvidentirajUcesce      → finalizuje učešće dva igrača na turniru
**
**              Sve procedure:
**                - imaju WITH ENCRYPTION (enkapsulacija impl sloja)
**                - koriste SET XACT_ABORT ON
**                - određuju @ProcName sa QUOTENAME (dinamički naziv za log)
**                - čitaju poruke grešaka iz impl.tblErrorCatalog
**                - koriste impl.uprLogError za upis u log (DRY princip)
**                - koriste THROW umesto RAISERROR
**                - u CATCH bloku čuvaju ERROR_NUMBER/MESSAGE odmah u
**                  lokalne promenljive (pre bilo kog drugog poziva)
**
**  DATUM:      15.03.2026.
**  AUTORI:     Tijana Milosavljević 2022/0009 i Strahinja Mitov 2022/0022
**  MENTORI:    Prof. dr Saša D. Lazarević i Kristina S. Jovanović
*/

USE [turnir];
GO

-- =====================================================
-- 1. spec.upr_ProveriAktivnost
--    Javna procedura koja proverava da li član ima
--    aktivnosti koje onemogućavaju promenu uloge:
--      - Igrač: postoje učešća u tblUcesce
--      - Moderator: vodi turnire u tblTurnir
--      - Admin: nema SPI restrikcija za promenu
--    Vraća jedan red sa kolonom ImaAktivnost BIT:
--      1 → ima aktivnosti, uloga se zaključava u formi
--      0 → nema aktivnosti, uloga se može menjati
--    Koristi je: api_win.CLAN_PROVERI_AKTIVNOST
--    Javna procedura: spec sloj (spec → impl).
-- =====================================================
CREATE OR ALTER PROCEDURE spec.upr_ProveriAktivnost(
    @IdClana INT,
    @Uloga   NVARCHAR(20))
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
    -- SPI: Član mora postojati (ErrorCode 2004)
    -- -----------------------------------------------
    IF NOT EXISTS (SELECT 1 FROM impl.tblClan WHERE Id = @IdClana)
    BEGIN
        SELECT @Msg = ErrorMessage, @SqlThrowCode = SqlThrowCode
        FROM impl.tblErrorCatalog WHERE ErrorCode = 2004;
        EXEC impl.uprLogError @ErrorNumber = 2004, @ErrorMessage = @Msg, @ProcedureName = @ProcName;
        THROW @SqlThrowCode, @Msg, 1;
    END;

    BEGIN TRY
        SELECT ImaAktivnost = CAST(
            CASE
                WHEN @Uloga = N'Igrac'
                     AND EXISTS (SELECT 1 FROM impl.tblUcesce WHERE Id_igraca = @IdClana)
                THEN 1
                WHEN @Uloga = N'Moderator'
                     AND EXISTS (SELECT 1 FROM impl.tblTurnir WHERE Id_moderatora = @IdClana)
                THEN 1
                ELSE 0
            END
        AS BIT);
    END TRY
    BEGIN CATCH
        DECLARE @ErrNum INT           = ERROR_NUMBER();
        DECLARE @ErrMsg NVARCHAR(400) = ERROR_MESSAGE();
        EXEC impl.uprLogError @ErrorNumber = @ErrNum, @ErrorMessage = @ErrMsg, @ProcedureName = @ProcName;
        THROW;
    END CATCH;
END;
GO

-- =====================================================
-- 2. spec.upr_VratiSpecifikaciju
--    Javna procedura koja vraća specijalni podatak
--    za člana u zavisnosti od uloge:
--      Igrac     → Rang i Ostvareni_poeni
--      Moderator → Broj_sertifikata
--      Admin     → Broj_ugovora
--    Koristi je: api_win.CLAN_VRATI_SPECIFIKACIJU
--    Javna procedura: spec sloj (spec → impl).
-- =====================================================
CREATE OR ALTER PROCEDURE spec.upr_VratiSpecifikaciju(
    @IdClana INT,
    @Uloga   NVARCHAR(20))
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
    -- SPI: Član mora postojati (ErrorCode 2004)
    -- -----------------------------------------------
    IF NOT EXISTS (SELECT 1 FROM impl.tblClan WHERE Id = @IdClana)
    BEGIN
        SELECT @Msg = ErrorMessage, @SqlThrowCode = SqlThrowCode
        FROM impl.tblErrorCatalog WHERE ErrorCode = 2004;
        EXEC impl.uprLogError @ErrorNumber = 2004, @ErrorMessage = @Msg, @ProcedureName = @ProcName;
        THROW @SqlThrowCode, @Msg, 1;
    END;

    BEGIN TRY
        IF @Uloga = N'Igrac'
        BEGIN
            SELECT
                [Rang]            = i.Rang,
                [OstvareniPoeni]  = i.Ostvareni_poeni
            FROM impl.tblIgrac AS i
            WHERE i.Id_clana = @IdClana;
        END
        ELSE IF @Uloga = N'Moderator'
        BEGIN
            SELECT
                [BrojSertifikata] = m.Broj_sertifikata
            FROM impl.tblModerator AS m
            WHERE m.Id_clana = @IdClana;
        END
        ELSE IF @Uloga = N'Admin'
        BEGIN
            SELECT
                [BrojUgovora] = a.Broj_ugovora
            FROM impl.tblAdministrator AS a
            WHERE a.Id_clana = @IdClana;
        END;
    END TRY
    BEGIN CATCH
        DECLARE @ErrNum INT           = ERROR_NUMBER();
        DECLARE @ErrMsg NVARCHAR(400) = ERROR_MESSAGE();
        EXEC impl.uprLogError @ErrorNumber = @ErrNum, @ErrorMessage = @ErrMsg, @ProcedureName = @ProcName;
        THROW;
    END CATCH;
END;
GO

-- =====================================================
-- 3. spec.upr_VratiKorisnikaPoClanu
--    Javna procedura koja vraća korisnički nalog
--    za izabranog člana — koristi se u formi
--    UpravljajClanom.cs radi prepopunjavanja polja.
--    SPI provera: član mora postojati (ErrorCode 2004).
--    Koristi je: api_win.KORISNIK_VRATI_PO_CLANU
--    Javna procedura: spec sloj (spec → impl).
-- =====================================================
CREATE OR ALTER PROCEDURE spec.upr_VratiKorisnikaPoClanu(@IdClana INT)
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
    -- SPI: Član mora postojati (ErrorCode 2004)
    -- -----------------------------------------------
    IF NOT EXISTS (SELECT 1 FROM impl.tblClan WHERE Id = @IdClana)
    BEGIN
        SELECT @Msg = ErrorMessage, @SqlThrowCode = SqlThrowCode
        FROM impl.tblErrorCatalog WHERE ErrorCode = 2004;
        EXEC impl.uprLogError @ErrorNumber = 2004, @ErrorMessage = @Msg, @ProcedureName = @ProcName;
        THROW @SqlThrowCode, @Msg, 1;
    END;

    BEGIN TRY
        SELECT
            [IdClana]         = k.IdClana,
            [KorisnickoIme]   = k.KorisnickoIme,
            [Lozinka]         = k.Lozinka,
            [Uloga]           = k.Uloga,
            [Ime]             = c.Ime,
            [Prezime]         = c.Prezime,
            [BrojTelefona]    = c.Broj_telefona,
            [DatumUclanjenja] = c.Datum_uclanjenja
        FROM spec.vw_KORISNIK AS k
        INNER JOIN impl.tblClan AS c ON c.Id = k.IdClana
        WHERE k.IdClana = @IdClana;
    END TRY
    BEGIN CATCH
        DECLARE @ErrNum INT           = ERROR_NUMBER();
        DECLARE @ErrMsg NVARCHAR(400) = ERROR_MESSAGE();
        EXEC impl.uprLogError @ErrorNumber = @ErrNum, @ErrorMessage = @ErrMsg, @ProcedureName = @ProcName;
        THROW;
    END CATCH;
END;
GO

-- =====================================================
-- 4. spec.upr_VratiIgrace
--    Javna procedura koja vraća listu svih igrača
--    sa detaljnim podacima (telefon, rang, poeni,
--    korisničko ime) — koristi spec.vw_IGRACI_DETALJI.
--    Koristi je: api_win.IGRAC_VRATI_LISTU
--    Javna procedura: spec sloj (spec → impl).
-- =====================================================
CREATE OR ALTER PROCEDURE spec.upr_VratiIgrace
WITH ENCRYPTION
AS
BEGIN
    SET XACT_ABORT ON;
    SET NOCOUNT ON;

    DECLARE @ProcName NVARCHAR(256) =
        QUOTENAME(OBJECT_SCHEMA_NAME(@@PROCID)) + N'.' +
        QUOTENAME(OBJECT_NAME(@@PROCID));

    BEGIN TRY
        SELECT
            [Id]            = i.[Id],
            [Ime]           = i.[Ime],
            [Prezime]       = i.[Prezime],
            [BrojTelefona]  = i.[BrojTelefona],
            [Rang]          = i.[Rang],
            [Poeni]         = i.[Poeni],
            [KorisnickoIme] = i.[KorisnickoIme]
        FROM spec.vw_IGRACI_DETALJI AS i
        ORDER BY i.[Prezime], i.[Ime];
    END TRY
    BEGIN CATCH
        DECLARE @ErrNum INT           = ERROR_NUMBER();
        DECLARE @ErrMsg NVARCHAR(400) = ERROR_MESSAGE();
        EXEC impl.uprLogError @ErrorNumber = @ErrNum, @ErrorMessage = @ErrMsg, @ProcedureName = @ProcName;
        THROW;
    END CATCH;
END;
GO

-- =====================================================
-- 5. spec.upr_VratiProfilIgraca
--    Javna procedura koja vraća 2 result seta:
--      (1) Profil igrača — iz spec.vw_IGRACI_DETALJI
--      (2) Lista učešća — iz spec.vw_UCESCE_IGRACA
--    SPI provera: igrač mora postojati (ErrorCode 2004).
--    Koristi je: api_win.IGRAC_VRATI_PROFIL
--    Javna procedura: spec sloj (spec → impl).
-- =====================================================
CREATE OR ALTER PROCEDURE spec.upr_VratiProfilIgraca(@IdIgraca INT)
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
    -- SPI: Igrač mora postojati (ErrorCode 2004)
    -- -----------------------------------------------
    IF NOT EXISTS (SELECT 1 FROM impl.tblIgrac WHERE Id_clana = @IdIgraca)
    BEGIN
        SELECT @Msg = ErrorMessage, @SqlThrowCode = SqlThrowCode
        FROM impl.tblErrorCatalog WHERE ErrorCode = 2004;
        EXEC impl.uprLogError @ErrorNumber = 2004, @ErrorMessage = @Msg, @ProcedureName = @ProcName;
        THROW @SqlThrowCode, @Msg, 1;
    END;

    BEGIN TRY
        SELECT
            [Id]            = i.[Id],
            [Ime]           = i.[Ime],
            [Prezime]       = i.[Prezime],
            [BrojTelefona]  = i.[BrojTelefona],
            [Rang]          = i.[Rang],
            [Poeni]         = i.[Poeni],
            [KorisnickoIme] = i.[KorisnickoIme]
        FROM spec.vw_IGRACI_DETALJI AS i
        WHERE i.Id = @IdIgraca;

        SELECT
            [IdTurnira]       = u.[IdTurnira],
            [TurnirNaziv]     = u.[TurnirNaziv],
            [DatumOdrzavanja] = u.[DatumOdrzavanja],
            [NazivIgre]       = u.[NazivIgre],
            [PoeniNaTurniru]  = u.[PoeniNaTurniru],
            [Plasman]         = u.[Plasman]
        FROM spec.vw_UCESCE_IGRACA AS u
        WHERE u.IdIgraca = @IdIgraca
        ORDER BY u.DatumOdrzavanja DESC;
    END TRY
    BEGIN CATCH
        DECLARE @ErrNum INT           = ERROR_NUMBER();
        DECLARE @ErrMsg NVARCHAR(400) = ERROR_MESSAGE();
        EXEC impl.uprLogError @ErrorNumber = @ErrNum, @ErrorMessage = @ErrMsg, @ProcedureName = @ProcName;
        THROW;
    END CATCH;
END;
GO

-- =====================================================
-- 6. spec.upr_VratiStatistikuIgraca
--    Javna procedura koja vraća kompletnu statistiku
--    igrača pozivom spec.fnt_StatistikaIgraca:
--      BrojTurnira, UkupnoPoena, BrojPobeda,
--      ProcenatPobeda
--    SPI provera: igrač mora postojati (ErrorCode 2004).
--    Koristi je: api_win.IGRAC_VRATI_STATISTIKU
--    Javna procedura: spec sloj (spec → impl).
-- =====================================================
CREATE OR ALTER PROCEDURE spec.upr_VratiStatistikuIgraca(@IdIgraca INT)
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
    -- SPI: Igrač mora postojati (ErrorCode 2004)
    -- -----------------------------------------------
    IF NOT EXISTS (SELECT 1 FROM impl.tblIgrac WHERE Id_clana = @IdIgraca)
    BEGIN
        SELECT @Msg = ErrorMessage, @SqlThrowCode = SqlThrowCode
        FROM impl.tblErrorCatalog WHERE ErrorCode = 2004;
        EXEC impl.uprLogError @ErrorNumber = 2004, @ErrorMessage = @Msg, @ProcedureName = @ProcName;
        THROW @SqlThrowCode, @Msg, 1;
    END;

    BEGIN TRY
        SELECT
            [BrojTurnira]    = s.BrojTurnira,
            [UkupnoPoena]    = s.UkupnoPoena,
            [BrojPobeda]     = s.BrojPobeda,
            [ProcenatPobeda] = s.ProcenatPobeda
        FROM spec.fnt_StatistikaIgraca(@IdIgraca) AS s;
    END TRY
    BEGIN CATCH
        DECLARE @ErrNum INT           = ERROR_NUMBER();
        DECLARE @ErrMsg NVARCHAR(400) = ERROR_MESSAGE();
        EXEC impl.uprLogError @ErrorNumber = @ErrNum, @ErrorMessage = @ErrMsg, @ProcedureName = @ProcName;
        THROW;
    END CATCH;
END;
GO

-- =====================================================
-- 7. spec.upr_VratiModeratoreListu
--    Javna procedura koja vraća listu svih moderatora
--    sa detaljnim podacima (telefon, sertifikat,
--    korisničko ime) — koristi spec.vw_MODERATORI_DETALJI.
--    Koristi je: api_win.MODERATOR_VRATI_LISTU
--    Javna procedura: spec sloj (spec → impl).
-- =====================================================
CREATE OR ALTER PROCEDURE spec.upr_VratiModeratoreListu
WITH ENCRYPTION
AS
BEGIN
    SET XACT_ABORT ON;
    SET NOCOUNT ON;

    DECLARE @ProcName NVARCHAR(256) =
        QUOTENAME(OBJECT_SCHEMA_NAME(@@PROCID)) + N'.' +
        QUOTENAME(OBJECT_NAME(@@PROCID));

    BEGIN TRY
        SELECT
            [Id]              = m.[Id],
            [Ime]             = m.[Ime],
            [Prezime]         = m.[Prezime],
            [BrojTelefona]    = m.[BrojTelefona],
            [BrojSertifikata] = m.[BrojSertifikata],
            [KorisnickoIme]   = m.[KorisnickoIme]
        FROM spec.vw_MODERATORI_DETALJI AS m
        ORDER BY m.[Prezime], m.[Ime];
    END TRY
    BEGIN CATCH
        DECLARE @ErrNum INT           = ERROR_NUMBER();
        DECLARE @ErrMsg NVARCHAR(400) = ERROR_MESSAGE();
        EXEC impl.uprLogError @ErrorNumber = @ErrNum, @ErrorMessage = @ErrMsg, @ProcedureName = @ProcName;
        THROW;
    END CATCH;
END;
GO

-- =====================================================
-- 8. spec.upr_VratiDetaljeModeratora
--    Javna procedura koja vraća detalje jednog
--    moderatora po Id — koristi spec.vw_MODERATORI_DETALJI.
--    SPI provera: moderator mora postojati (ErrorCode 2004).
--    Koristi je: api_win.MODERATOR_VRATI_DETALJE
--    Javna procedura: spec sloj (spec → impl).
-- =====================================================
CREATE OR ALTER PROCEDURE spec.upr_VratiDetaljeModeratora(@IdModera INT)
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
    -- SPI: Moderator mora postojati (ErrorCode 2004)
    -- -----------------------------------------------
    IF NOT EXISTS (SELECT 1 FROM impl.tblModerator WHERE Id_clana = @IdModera)
    BEGIN
        SELECT @Msg = ErrorMessage, @SqlThrowCode = SqlThrowCode
        FROM impl.tblErrorCatalog WHERE ErrorCode = 2004;
        EXEC impl.uprLogError @ErrorNumber = 2004, @ErrorMessage = @Msg, @ProcedureName = @ProcName;
        THROW @SqlThrowCode, @Msg, 1;
    END;

    BEGIN TRY
        SELECT
            [Id]              = m.[Id],
            [Ime]             = m.[Ime],
            [Prezime]         = m.[Prezime],
            [BrojTelefona]    = m.[BrojTelefona],
            [BrojSertifikata] = m.[BrojSertifikata],
            [KorisnickoIme]   = m.[KorisnickoIme]
        FROM spec.vw_MODERATORI_DETALJI AS m
        WHERE m.Id = @IdModera;
    END TRY
    BEGIN CATCH
        DECLARE @ErrNum INT           = ERROR_NUMBER();
        DECLARE @ErrMsg NVARCHAR(400) = ERROR_MESSAGE();
        EXEC impl.uprLogError @ErrorNumber = @ErrNum, @ErrorMessage = @ErrMsg, @ProcedureName = @ProcName;
        THROW;
    END CATCH;
END;
GO

-- =====================================================
-- 9. spec.upr_VratiAdmineListu
--    Javna procedura koja vraća listu svih administratora
--    sa detaljnim podacima (telefon, ugovor, korisničko
--    ime) — koristi spec.vw_ADMINI_DETALJI.
--    Koristi je: api_win.ADMIN_VRATI_LISTU
--    Javna procedura: spec sloj (spec → impl).
-- =====================================================
CREATE OR ALTER PROCEDURE spec.upr_VratiAdmineListu
WITH ENCRYPTION
AS
BEGIN
    SET XACT_ABORT ON;
    SET NOCOUNT ON;

    DECLARE @ProcName NVARCHAR(256) =
        QUOTENAME(OBJECT_SCHEMA_NAME(@@PROCID)) + N'.' +
        QUOTENAME(OBJECT_NAME(@@PROCID));

    BEGIN TRY
        SELECT
            [Id]            = a.[Id],
            [Ime]           = a.[Ime],
            [Prezime]       = a.[Prezime],
            [BrojTelefona]  = a.[BrojTelefona],
            [BrojUgovora]   = a.[BrojUgovora],
            [KorisnickoIme] = a.[KorisnickoIme]
        FROM spec.vw_ADMINI_DETALJI AS a
        ORDER BY a.[Prezime], a.[Ime];
    END TRY
    BEGIN CATCH
        DECLARE @ErrNum INT           = ERROR_NUMBER();
        DECLARE @ErrMsg NVARCHAR(400) = ERROR_MESSAGE();
        EXEC impl.uprLogError @ErrorNumber = @ErrNum, @ErrorMessage = @ErrMsg, @ProcedureName = @ProcName;
        THROW;
    END CATCH;
END;
GO

-- =====================================================
-- 10. spec.upr_VratiTurnireZaModeratora
--     Javna procedura koja vraća listu turnira
--     koje vodi dati moderator — koristi
--     spec.vw_TURNIRI_ZA_MOD filtriran po @IdModera.
--     SPI provera: moderator mora postojati (ErrorCode 2004).
--     Koristi je: api_win.TURNIRI_VRATI_ZA_MODERATORA
--     Javna procedura: spec sloj (spec → impl).
-- =====================================================
CREATE OR ALTER PROCEDURE spec.upr_VratiTurnireZaModeratora(@IdModera INT)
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
    -- SPI: Moderator mora postojati (ErrorCode 2004)
    -- -----------------------------------------------
    IF NOT EXISTS (SELECT 1 FROM impl.tblModerator WHERE Id_clana = @IdModera)
    BEGIN
        SELECT @Msg = ErrorMessage, @SqlThrowCode = SqlThrowCode
        FROM impl.tblErrorCatalog WHERE ErrorCode = 2004;
        EXEC impl.uprLogError @ErrorNumber = 2004, @ErrorMessage = @Msg, @ProcedureName = @ProcName;
        THROW @SqlThrowCode, @Msg, 1;
    END;

    BEGIN TRY
        SELECT
            [Id]              = t.[Id],
            [Naziv]           = t.[Naziv],
            [DatumOdrzavanja] = t.[DatumOdrzavanja],
            [NagradniFond]    = t.[NagradniFond],
            [IgraNaziv]       = t.[IgraNaziv]
        FROM spec.vw_TURNIRI_ZA_MOD AS t
        WHERE t.IdModeratora = @IdModera
        ORDER BY t.DatumOdrzavanja DESC;
    END TRY
    BEGIN CATCH
        DECLARE @ErrNum INT           = ERROR_NUMBER();
        DECLARE @ErrMsg NVARCHAR(400) = ERROR_MESSAGE();
        EXEC impl.uprLogError @ErrorNumber = @ErrNum, @ErrorMessage = @ErrMsg, @ProcedureName = @ProcName;
        THROW;
    END CATCH;
END;
GO

-- =====================================================
-- 11. spec.upr_EvidentirajUcesce
--     Javna procedura koja finalizuje učešće dva
--     igrača na turniru — upisuje ili ažurira
--     ukupne poene i plasman (Pobednik/Gubitnik)
--     u tabeli impl.tblUcesce.
--     Plasman se određuje poređenjem ukupnih poena:
--       Pobednik → igrač sa više poena
--       Gubitnik → igrač sa manje poena
--       Pri jednakim poenima: Igrač1 = Pobednik
--     SPI provere (iznad transakcije):
--       - Turnir mora postojati (ErrorCode 6004)
--       - Igrač 1 mora postojati (ErrorCode 6005)
--       - Igrač 2 mora postojati (ErrorCode 6006)
--     Koristi je: api_win.TURNIR_EVIDENTIRAJ_UCESCE
--     Javna procedura: spec sloj (spec → impl).
-- =====================================================
CREATE OR ALTER PROCEDURE spec.upr_EvidentirajUcesce(
    @IdTurnira INT,
    @IdIgraca1 INT,
    @Ukupno1   DECIMAL(18,2),
    @IdIgraca2 INT,
    @Ukupno2   DECIMAL(18,2))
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
    -- SPI: Turnir mora postojati (ErrorCode 6004)
    -- -----------------------------------------------
    IF NOT EXISTS (SELECT 1 FROM impl.tblTurnir WHERE Id = @IdTurnira)
    BEGIN
        SELECT @Msg = ErrorMessage, @SqlThrowCode = SqlThrowCode
        FROM impl.tblErrorCatalog WHERE ErrorCode = 6004;
        EXEC impl.uprLogError @ErrorNumber = 6004, @ErrorMessage = @Msg, @ProcedureName = @ProcName;
        THROW @SqlThrowCode, @Msg, 1;
    END;

    -- -----------------------------------------------
    -- SPI: Igrač 1 mora postojati (ErrorCode 6005)
    -- -----------------------------------------------
    IF NOT EXISTS (SELECT 1 FROM impl.tblIgrac WHERE Id_clana = @IdIgraca1)
    BEGIN
        SELECT @Msg = ErrorMessage, @SqlThrowCode = SqlThrowCode
        FROM impl.tblErrorCatalog WHERE ErrorCode = 6005;
        EXEC impl.uprLogError @ErrorNumber = 6005, @ErrorMessage = @Msg, @ProcedureName = @ProcName;
        THROW @SqlThrowCode, @Msg, 1;
    END;

    -- -----------------------------------------------
    -- SPI: Igrač 2 mora postojati (ErrorCode 6006)
    -- -----------------------------------------------
    IF NOT EXISTS (SELECT 1 FROM impl.tblIgrac WHERE Id_clana = @IdIgraca2)
    BEGIN
        SELECT @Msg = ErrorMessage, @SqlThrowCode = SqlThrowCode
        FROM impl.tblErrorCatalog WHERE ErrorCode = 6006;
        EXEC impl.uprLogError @ErrorNumber = 6006, @ErrorMessage = @Msg, @ProcedureName = @ProcName;
        THROW @SqlThrowCode, @Msg, 1;
    END;

    DECLARE @Plasman1 NVARCHAR(20) = CASE WHEN @Ukupno1 >= @Ukupno2 THEN N'Pobednik' ELSE N'Gubitnik' END;
    DECLARE @Plasman2 NVARCHAR(20) = CASE WHEN @Ukupno2 >  @Ukupno1 THEN N'Pobednik' ELSE N'Gubitnik' END;

    BEGIN TRY
        BEGIN TRANSACTION;

            IF EXISTS (SELECT 1 FROM impl.tblUcesce
                       WHERE Id_turnira = @IdTurnira AND Id_igraca = @IdIgraca1)
            BEGIN
                UPDATE impl.tblUcesce
                SET Ukupan_broj_poena = @Ukupno1,
                    Plasman           = @Plasman1
                WHERE Id_turnira = @IdTurnira AND Id_igraca = @IdIgraca1;
            END
            ELSE
            BEGIN
                INSERT INTO impl.tblUcesce (Id_turnira, Id_igraca, Ukupan_broj_poena, Plasman)
                VALUES (@IdTurnira, @IdIgraca1, @Ukupno1, @Plasman1);
            END;

            IF EXISTS (SELECT 1 FROM impl.tblUcesce
                       WHERE Id_turnira = @IdTurnira AND Id_igraca = @IdIgraca2)
            BEGIN
                UPDATE impl.tblUcesce
                SET Ukupan_broj_poena = @Ukupno2,
                    Plasman           = @Plasman2
                WHERE Id_turnira = @IdTurnira AND Id_igraca = @IdIgraca2;
            END
            ELSE
            BEGIN
                INSERT INTO impl.tblUcesce (Id_turnira, Id_igraca, Ukupan_broj_poena, Plasman)
                VALUES (@IdTurnira, @IdIgraca2, @Ukupno2, @Plasman2);
            END;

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

PRINT '------------------------------------------------------------------';
PRINT N'  spec procedure za VratiPodatke su kreirane - ' + FORMAT(GETDATE(), '', 'sr-latn-RS');
PRINT '------------------------------------------------------------------';
GO
