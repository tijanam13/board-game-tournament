/*
**  PROJEKAT:   PRP - Programiranje repozitorijuma podataka
**              PRIMER: Turnir
**  DATOTEKA:   10_spec_upr_Igra.sql
**  OPIS:       Kreiranje spec procedura za entitet IGRA.
**
**              spec.upr_InsertIgra → Insert IGRA (restrict osnovna igra)
**              spec.upr_UpdateIgra → Update podataka o igri
**              spec.upr_DeleteIgra → Delete restrict (ekspanzije i turniri)
**
**              Sve procedure:
**                - imaju WITH ENCRYPTION (enkapsulacija impl sloja)
**                - koriste SET XACT_ABORT ON (automatski ROLLBACK kod
**                  kritičnih grešaka koje TRY-CATCH ne hvata)
**                - određuju @ProcName sa QUOTENAME (dinamički naziv za log)
**                - čitaju poruke grešaka iz impl.tblErrorCatalog
**                - koriste impl.uprLogError za upis u log (DRY princip)
**                - koriste THROW umesto RAISERROR
**                - VPI i SPI provere su IZVAN transakcije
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
-- 1. spec.upr_InsertIgra
--    Javna procedura za unos nove igre.
--    Podržava unos i osnovnih igara i ekspanzija:
--      @IdOsnovne = NULL  → osnovna igra
--      @IdOsnovne = N     → ekspanzija igre sa Id=N
--    VPI provere (iznad transakcije):
--      - Naziv mora biti neprazan (ErrorCode 3001)
--      - Kategorija mora biti neprazna (ErrorCode 3002)
--    SPI provere (iznad transakcije):
--      - Naziv mora biti jedinstven (ErrorCode 4001)
--      - Navedena osnovna igra mora postojati (ErrorCode 4002)
--    Po uspešnom unosu vraća @NoviId = Id nove igre
--    (SCOPE_IDENTITY() — bezbedan u višekorisničkom okruženju).
--    Nema BEGIN TRANSACTION jer je samo jedan INSERT —
--    atomičnost je garantovana samim INSERT-om.
--    Javna procedura: spec sloj (spec → impl).
-- =====================================================
CREATE OR ALTER PROCEDURE spec.upr_InsertIgra(
    @Naziv      NVARCHAR(50),
    @Kategorija NVARCHAR(50),
    @IdOsnovne  INT = NULL,
    @NoviId     INT OUTPUT)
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
    -- VPI: Naziv mora biti neprazan (ErrorCode 3001)
    -- -----------------------------------------------
    IF @Naziv IS NULL OR LTRIM(RTRIM(@Naziv)) = N''
    BEGIN
        SELECT @Msg = ErrorMessage, @SqlThrowCode = SqlThrowCode
        FROM impl.tblErrorCatalog WHERE ErrorCode = 3001;
        EXEC impl.uprLogError @ErrorNumber = 3001, @ErrorMessage = @Msg, @ProcedureName = @ProcName;
        THROW @SqlThrowCode, @Msg, 1;
    END;

    -- -----------------------------------------------
    -- VPI: Kategorija mora biti neprazna (ErrorCode 3002)
    -- -----------------------------------------------
    IF @Kategorija IS NULL OR LTRIM(RTRIM(@Kategorija)) = N''
    BEGIN
        SELECT @Msg = ErrorMessage, @SqlThrowCode = SqlThrowCode
        FROM impl.tblErrorCatalog WHERE ErrorCode = 3002;
        EXEC impl.uprLogError @ErrorNumber = 3002, @ErrorMessage = @Msg, @ProcedureName = @ProcName;
        THROW @SqlThrowCode, @Msg, 1;
    END;

    -- -----------------------------------------------
    -- SPI: Naziv mora biti jedinstven (ErrorCode 4001)
    -- Naziv igre je jedinstven u celom katalogu —
    -- ne mogu postojati dve igre sa istim nazivom.
    -- -----------------------------------------------
    IF EXISTS (SELECT 1 FROM impl.tblIgra WHERE Naziv = @Naziv)
    BEGIN
        SELECT @Msg = ErrorMessage, @SqlThrowCode = SqlThrowCode
        FROM impl.tblErrorCatalog WHERE ErrorCode = 4001;
        EXEC impl.uprLogError @ErrorNumber = 4001, @ErrorMessage = @Msg, @ProcedureName = @ProcName;
        THROW @SqlThrowCode, @Msg, 1;
    END;

    -- -----------------------------------------------
    -- SPI: Navedena osnovna igra mora postojati
    -- (ErrorCode 4002) — restrict varijanata.
    -- Provera se vrši samo ako je @IdOsnovne navedeno
    -- (NULL znači da je ovo osnovna igra, ne ekspanzija).
    -- -----------------------------------------------
    IF @IdOsnovne IS NOT NULL
       AND NOT EXISTS (SELECT 1 FROM impl.tblIgra WHERE Id = @IdOsnovne)
    BEGIN
        SELECT @Msg = ErrorMessage, @SqlThrowCode = SqlThrowCode
        FROM impl.tblErrorCatalog WHERE ErrorCode = 4002;
        EXEC impl.uprLogError @ErrorNumber = 4002, @ErrorMessage = @Msg, @ProcedureName = @ProcName;
        THROW @SqlThrowCode, @Msg, 1;
    END;

    -- -----------------------------------------------
    -- Unos igre. Nema BEGIN TRANSACTION jer je samo
    -- jedan INSERT — atomičnost je garantovana samim
    -- INSERT-om. SCOPE_IDENTITY() vraća Id novog
    -- reda u trenutnoj sesiji.
    -- -----------------------------------------------
    BEGIN TRY
        INSERT INTO impl.tblIgra (Naziv, Kategorija, Id_osnovne_igre)
        VALUES (@Naziv, @Kategorija, @IdOsnovne);

        SET @NoviId = SCOPE_IDENTITY();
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
-- 2. spec.upr_UpdateIgra
--    Javna procedura za izmenu podataka igre.
--    Može da menja naziv, kategoriju i vezu sa
--    osnovnom igrom (@IdOsnovne = NULL uklanja vezu,
--    tj. igra postaje osnovna).
--    SPI provere (iznad transakcije):
--      - Igra mora postojati (ErrorCode 4003)
--      - Novi naziv ne sme biti zauzet od druge igre (ErrorCode 4001)
--    Nema BEGIN TRANSACTION jer je samo jedan UPDATE.
--    Javna procedura: spec sloj (spec → impl).
-- =====================================================
CREATE OR ALTER PROCEDURE spec.upr_UpdateIgra(
    @Id         INT,
    @Naziv      NVARCHAR(50),
    @Kategorija NVARCHAR(50),
    @IdOsnovne  INT = NULL)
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
    -- SPI: Igra mora postojati (ErrorCode 4003)
    -- -----------------------------------------------
    IF NOT EXISTS (SELECT 1 FROM impl.tblIgra WHERE Id = @Id)
    BEGIN
        SELECT @Msg2 = ErrorMessage, @SqlThrowCode2 = SqlThrowCode
        FROM impl.tblErrorCatalog WHERE ErrorCode = 4003;
        EXEC impl.uprLogError @ErrorNumber = 4003, @ErrorMessage = @Msg2, @ProcedureName = @ProcName2;
        THROW @SqlThrowCode2, @Msg2, 1;
    END;

    -- -----------------------------------------------
    -- SPI: Novi naziv ne sme biti zauzet od druge
    -- igre (ErrorCode 4001).
    -- AND Id <> @Id: dozvoljeno je "promeniti" naziv
    -- u isti naziv — to nije greška (ostaje isto).
    -- -----------------------------------------------
    IF EXISTS (SELECT 1 FROM impl.tblIgra WHERE Naziv = @Naziv AND Id <> @Id)
    BEGIN
        SELECT @Msg2 = ErrorMessage, @SqlThrowCode2 = SqlThrowCode
        FROM impl.tblErrorCatalog WHERE ErrorCode = 4001;
        EXEC impl.uprLogError @ErrorNumber = 4001, @ErrorMessage = @Msg2, @ProcedureName = @ProcName2;
        THROW @SqlThrowCode2, @Msg2, 1;
    END;

    -- -----------------------------------------------
    -- Izmena igre. @IdOsnovne = NULL uklanja vezu
    -- sa osnovnom igrom (igra postaje osnovna).
    -- Nema BEGIN TRANSACTION jer je samo jedan UPDATE.
    -- -----------------------------------------------
    BEGIN TRY
        UPDATE impl.tblIgra
        SET Naziv           = @Naziv,
            Kategorija      = @Kategorija,
            Id_osnovne_igre = @IdOsnovne   
        WHERE Id = @Id;
    END TRY
    BEGIN CATCH
        DECLARE @ErrNum2 INT           = ERROR_NUMBER();
        DECLARE @ErrMsg2 NVARCHAR(400) = ERROR_MESSAGE();
        EXEC impl.uprLogError @ErrorNumber = @ErrNum2, @ErrorMessage = @ErrMsg2, @ProcedureName = @ProcName2;
        THROW;
    END CATCH;
END;
GO

-- =====================================================
-- 3. spec.upr_DeleteIgra
--    Javna procedura za brisanje igre.
--    Vrsta: Delete restrict — igra se ne može obrisati
--    ako za nju postoje ekspanzije ili ako je
--    korišćena u turnirima.
--    SPI provere (iznad transakcije):
--      - Igra mora postojati (ErrorCode 4006)
--      - Ne može se obrisati igra koja ima ekspanzije
--        (ErrorCode 4004) — restrict varijanata
--      - Ne može se obrisati igra korišćena u turniru
--        (ErrorCode 4005) — restrict varijanata
--    Nema BEGIN TRANSACTION jer je samo jedan DELETE.
--    Javna procedura: spec sloj (spec → impl).
-- =====================================================
CREATE OR ALTER PROCEDURE spec.upr_DeleteIgra(@Id INT)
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
    -- SPI: Igra mora postojati (ErrorCode 4006)
    -- -----------------------------------------------
    IF NOT EXISTS (SELECT 1 FROM impl.tblIgra WHERE Id = @Id)
    BEGIN
        SELECT @Msg3 = ErrorMessage, @SqlThrowCode3 = SqlThrowCode
        FROM impl.tblErrorCatalog WHERE ErrorCode = 4006;
        EXEC impl.uprLogError @ErrorNumber = 4006, @ErrorMessage = @Msg3, @ProcedureName = @ProcName3;
        THROW @SqlThrowCode3, @Msg3, 1;
    END;

    -- -----------------------------------------------
    -- SPI: Igra ne može biti obrisana ako ima
    -- ekspanzije (ErrorCode 4004) — restrict.
    -- Samoreferencijalni FK: Id_osnovne_igre ukazuje
    -- na osnovnu igru; ako postoji red sa ovim Id
    -- kao osnovnom igrom, postoje ekspanzije.
    -- -----------------------------------------------
    IF EXISTS (SELECT 1 FROM impl.tblIgra WHERE Id_osnovne_igre = @Id)
    BEGIN
        SELECT @Msg3 = ErrorMessage, @SqlThrowCode3 = SqlThrowCode
        FROM impl.tblErrorCatalog WHERE ErrorCode = 4004;
        EXEC impl.uprLogError @ErrorNumber = 4004, @ErrorMessage = @Msg3, @ProcedureName = @ProcName3;
        THROW @SqlThrowCode3, @Msg3, 1;
    END;

    -- -----------------------------------------------
    -- SPI: Igra ne može biti obrisana ako je
    -- korišćena u turniru (ErrorCode 4005) — restrict.
    -- Turnir mora imati igru — brisanje igre bi
    -- narušilo integritet podataka turnira.
    -- -----------------------------------------------
    IF EXISTS (SELECT 1 FROM impl.tblTurnir WHERE Id_igre = @Id)
    BEGIN
        SELECT @Msg3 = ErrorMessage, @SqlThrowCode3 = SqlThrowCode
        FROM impl.tblErrorCatalog WHERE ErrorCode = 4005;
        EXEC impl.uprLogError @ErrorNumber = 4005, @ErrorMessage = @Msg3, @ProcedureName = @ProcName3;
        THROW @SqlThrowCode3, @Msg3, 1;
    END;

    -- -----------------------------------------------
    -- Brisanje igre. Nema BEGIN TRANSACTION jer je
    -- samo jedan DELETE — atomičnost je garantovana.
    -- -----------------------------------------------
    BEGIN TRY
        DELETE FROM impl.tblIgra WHERE Id = @Id;
    END TRY
    BEGIN CATCH
        DECLARE @ErrNum3 INT           = ERROR_NUMBER();
        DECLARE @ErrMsg3 NVARCHAR(400) = ERROR_MESSAGE();
        EXEC impl.uprLogError @ErrorNumber = @ErrNum3, @ErrorMessage = @ErrMsg3, @ProcedureName = @ProcName3;
        THROW;
    END CATCH;
END;
GO

-- =====================================================
-- TESTOVI
-- =====================================================

PRINT N'Test: Dodaj novu igru (osnovna)';
DECLARE @IgraId INT;
EXEC spec.upr_InsertIgra
    @Naziv      = N'Risk',
    @Kategorija = N'Strategija',
    @IdOsnovne  = NULL,
    @NoviId     = @IgraId OUTPUT;
PRINT N'  Novi Id igre: ' + CAST(@IgraId AS NVARCHAR);
GO

PRINT N'Test: Greška — dupli naziv';
BEGIN TRY
    DECLARE @IgraId INT;
    EXEC spec.upr_InsertIgra
        @Naziv = N'Šah', @Kategorija = N'Strategija',
        @NoviId = @IgraId OUTPUT;
END TRY
BEGIN CATCH
    PRINT N'  Greška (SQL:' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

PRINT N'Test: Greška — brisanje igre koja ima ekspanzije';
BEGIN TRY
    EXEC spec.upr_DeleteIgra @Id = 1;
END TRY
BEGIN CATCH
    PRINT N'  Greška (SQL:' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

PRINT '------------------------------------------------------------------';
PRINT N'  spec procedure za Igru su kreirane - ' + FORMAT(GETDATE(), '', 'sr-latn-RS');
PRINT '------------------------------------------------------------------';
GO
