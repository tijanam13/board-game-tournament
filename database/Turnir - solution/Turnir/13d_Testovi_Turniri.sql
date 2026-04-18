/*
**  PROJEKAT:   PRP - Programiranje repozitorijuma podataka
**              PRIMER: Turnir
**  DATOTEKA:   13d_Testovi_Turniri.sql
**  OPIS:       Testovi za upravljanje turnirima i partijama.
**
**              BLOK 12 — PrikazTurnira.cs
**                Forma se otvara i puni DataGridView turnirima.
**                txtPretraga filtrira lokalno (LIKE).
**                Broker: VratiSveTurnire() → SELECT * FROM api_win.VW_TURNIRI_PRIKAZ
**
**              BLOK 13 — DodajTurnir.cs (btnDodajTurnir_Click)
**                Korisnik kreira turnir i dodaje partije.
**                Broker: SacuvajKompletanTurnir() poziva redom:
**                  1. api_win.TURNIR_ZAPOCNI          → @NoviId OUTPUT
**                  2. api_win.TURNIR_DODAJ_PARTIJU     → za svaku partiju
**                  3. api_win.TURNIR_EVIDENTIRAJ_UCESCE
**
**              BLOK 14 — UpravljajTurnirom.cs (Load)
**                Forma se otvara, učitava detalje turnira (2 result seta).
**                Broker: VratiTurnirSaPartijama() → api_win.TURNIR_VRATI_DETALJE
**
**              BLOK 15 — UpravljajTurnirom.cs (btnSacuvajPromene)
**                Broker: IzmeniKompletanTurnir() poziva redom:
**                  1. api_win.TURNIR_IZMENI_ZAPOCNI     (briše stare partije/učešća)
**                  2. api_win.TURNIR_DODAJ_PARTIJU      (dodaje nove)
**                  3. api_win.TURNIR_EVIDENTIRAJ_UCESCE
**
**              BLOK 16 — UpravljajTurnirom.cs (btnPotvrdiBrisanje)
**                Samo Admin vidi dugme "Obriši turnir".
**                Broker: ObrisiTurnir() → api_win.TURNIR_OBRISI
**
**  DATUM:      15.03.2026.
**  AUTORI:     Tijana Milosavljević 2022/0009 i Strahinja Mitov 2022/0022
**  MENTORI:    Prof. dr Saša D. Lazarević i Kristina S. Jovanović
**  LEGENDA:    [+] pozitivan ishod    [-] negativan ishod (očekivana greška)
*/

USE [turnir];
GO

PRINT N'';
PRINT N'=========================================';
PRINT N'  13d — TESTOVI: Upravljanje turnirima';
PRINT N'=========================================';
PRINT N'';

-- ==============================================
-- BLOK 12: PrikazTurnira.cs → VW_TURNIRI_PRIKAZ
-- ==============================================
PRINT N'--- BLOK 12: PrikazTurnira.cs → VW_TURNIRI_PRIKAZ ---';

-- Test 12.1 [+]: Prikaz svih turnira 
PRINT N'Test 12.1 [+]: Prikaz svih turnira';
SELECT * FROM api_win.VW_TURNIRI_PRIKAZ ORDER BY Id;
GO

-- Test 12.2 [+]: Pretraga po nazivu 
PRINT N'Test 12.2 [+]: Filter turnira koji sadrže Sah u nazivu';
SELECT * FROM api_win.VW_TURNIRI_PRIKAZ WHERE Naziv LIKE N'%Sah%';
GO

-- ==============================================================================
-- BLOK 13: DodajTurnir.cs → TURNIR_ZAPOCNI + DODAJ_PARTIJU + EVIDENTIRAJ_UCESCE
-- ==============================================================================
PRINT N'';
PRINT N'--- BLOK 13: DodajTurnir.cs → TURNIR_ZAPOCNI + DODAJ_PARTIJU + EVIDENTIRAJ ---';

-- Test 13.1 [+]: Kreiraj kompletan turnir sa 2 partije
PRINT N'Test 13.1 [+]: Kreiraj turnir Letnji Sah Kup (2 partije, igrači Id=1 i Id=2)';
BEGIN TRY
    DECLARE @TId INT;
    EXEC api_win.TURNIR_ZAPOCNI
        @Naziv = N'Letnji Sah Kup',
        @NagradniFond = 1500.00,
        @Datum = '2025-07-15',
        @IdIgre = 1,
        @IdModeratora = 4,
        @NoviId = @TId OUTPUT;
    PRINT N'  Turnir kreiran, Id: ' + CAST(@TId AS NVARCHAR);

    EXEC api_win.TURNIR_DODAJ_PARTIJU
        @IdTurnira = @TId, @RedniBroj = 1, @Trajanje = 45.00,
        @IdIgraca1 = 1, @IdIgraca2 = 2,
        @Poeni1 = 30.00, @Poeni2 = 20.00;
    PRINT N'  Partija 1 dodata.';

    EXEC api_win.TURNIR_DODAJ_PARTIJU
        @IdTurnira = @TId, @RedniBroj = 2, @Trajanje = 55.00,
        @IdIgraca1 = 1, @IdIgraca2 = 2,
        @Poeni1 = 40.00, @Poeni2 = 25.00;
    PRINT N'  Partija 2 dodata.';

    EXEC api_win.TURNIR_EVIDENTIRAJ_UCESCE
        @IdTurnira = @TId,
        @IdIgraca1 = 1, @Ukupno1 = 70.00,
        @IdIgraca2 = 2, @Ukupno2 = 45.00;
    PRINT N'  Učešće evidentirano — Marko Pobednik, Ana Gubitnik.';
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 13.2 [-]: Turnir sa NagradniFond=0 
PRINT N'Test 13.2 [-]: Turnir sa NagradniFond=0 — očekivana greška';
BEGIN TRY
    DECLARE @TId INT;
    EXEC api_win.TURNIR_ZAPOCNI
        @Naziv = N'Test Turnir', @NagradniFond = 0,
        @Datum = '2025-08-01', @IdIgre = 1,
        @IdModeratora = 4, @NoviId = @TId OUTPUT;
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 13.3 [-]: Turnir sa nepostojećom igrom
PRINT N'Test 13.3 [-]: Turnir sa igrom Id=999 — očekivana greška';
BEGIN TRY
    DECLARE @TId INT;
    EXEC api_win.TURNIR_ZAPOCNI
        @Naziv = N'Test Turnir', @NagradniFond = 500,
        @Datum = '2025-08-01', @IdIgre = 999,
        @IdModeratora = 4, @NoviId = @TId OUTPUT;
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 13.4 [-]: Partija — isti igrač na obe pozicije
PRINT N'Test 13.4 [-]: Partija sa istim igračem na oba mesta — očekivana greška';
BEGIN TRY
    EXEC api_win.TURNIR_DODAJ_PARTIJU
        @IdTurnira = 1, @RedniBroj = 99, @Trajanje = 30.00,
        @IdIgraca1 = 1, @IdIgraca2 = 1,
        @Poeni1 = 20.00, @Poeni2 = 20.00;
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 13.5 [-]: Partija sa trajanjem 0 
PRINT N'Test 13.5 [-]: Partija sa trajanjem=0 — očekivana greška';
BEGIN TRY
    EXEC api_win.TURNIR_DODAJ_PARTIJU
        @IdTurnira = 1, @RedniBroj = 99, @Trajanje = 0,
        @IdIgraca1 = 1, @IdIgraca2 = 2,
        @Poeni1 = 20.00, @Poeni2 = 15.00;
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- ============================================================
-- BLOK 14: UpravljajTurnirom.cs (Load) → TURNIR_VRATI_DETALJE
-- ============================================================
PRINT N'';
PRINT N'--- BLOK 14: UpravljajTurnirom.cs (Load) → TURNIR_VRATI_DETALJE ---';

-- Test 14.1 [+]: Vrati detalje turnira Id=1 — 2 result seta
PRINT N'Test 14.1 [+]: Vrati detalje turnira Id=1 (Prolecni Sah Turnir)';
BEGIN TRY
    EXEC api_win.TURNIR_VRATI_DETALJE @IdTurnira = 1;
    PRINT N'  Podaci turnira i partije učitani.';
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 14.2 [+]: Vrati detalje novokreiranog turnira 
PRINT N'Test 14.2 [+]: Vrati detalje turnira Letnji Sah Kup';
BEGIN TRY
    DECLARE @LId INT = (
        SELECT TOP 1 Id FROM impl.tblTurnir WHERE Naziv = N'Letnji Sah Kup'
    );
    EXEC api_win.TURNIR_VRATI_DETALJE @IdTurnira = @LId;
    PRINT N'  Podaci turnira i 2 partije učitani.';
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 14.3 [-]: Vrati detalje turnira koji ne postoji
PRINT N'Test 14.3 [-]: Vrati detalje turnira Id=999 — očekivana greška';
BEGIN TRY
    EXEC api_win.TURNIR_VRATI_DETALJE @IdTurnira = 999;
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- ==========================================================================
-- BLOK 15: UpravljajTurnirom.cs (btnSacuvajPromene) → TURNIR_IZMENI_ZAPOCNI
-- ==========================================================================
PRINT N'';
PRINT N'--- BLOK 15: UpravljajTurnirom.cs (btnSacuvajPromene) → TURNIR_IZMENI_ZAPOCNI ---';

-- Test 15.1 [+]: Izmeni naziv i nagradni fond turnira
PRINT N'Test 15.1 [+]: Izmeni Letnji Sah Kup (povećaj nagradu na 3000)';
BEGIN TRY
    DECLARE @LId INT = (
        SELECT TOP 1 Id FROM impl.tblTurnir WHERE Naziv = N'Letnji Sah Kup'
    );
    EXEC api_win.TURNIR_IZMENI_ZAPOCNI
        @Id = @LId, @Naziv = N'Letnji Sah Kup 2025',
        @NagradniFond = 3000.00, @Datum = '2025-07-20',
        @IdIgre = 1, @IdMod = 4;
    PRINT N'  Turnir izmenjen.';

    EXEC api_win.TURNIR_DODAJ_PARTIJU
        @IdTurnira = @LId, @RedniBroj = 1, @Trajanje = 60.00,
        @IdIgraca1 = 1, @IdIgraca2 = 3,
        @Poeni1 = 50.00, @Poeni2 = 35.00;
    PRINT N'  Nova partija dodata.';

    EXEC api_win.TURNIR_EVIDENTIRAJ_UCESCE
        @IdTurnira = @LId,
        @IdIgraca1 = 1, @Ukupno1 = 50.00,
        @IdIgraca2 = 3, @Ukupno2 = 35.00;
    PRINT N'  Novo učešće evidentirano.';
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 15.2 [+]: Izmeni moderatora turnira Id=1
PRINT N'Test 15.2 [+]: Promeni moderatora turnira Id=1 (Id=4 → Id=5 pa nazad)';
BEGIN TRY
    EXEC api_win.TURNIR_IZMENI_ZAPOCNI
        @Id = 1, @Naziv = N'Prolecni Sah Turnir',
        @NagradniFond = 1000.00, @Datum = '2024-03-20',
        @IdIgre = 1, @IdMod = 5;

    EXEC api_win.TURNIR_IZMENI_ZAPOCNI
        @Id = 1, @Naziv = N'Prolecni Sah Turnir',
        @NagradniFond = 1000.00, @Datum = '2024-03-20',
        @IdIgre = 1, @IdMod = 4;
    PRINT N'  Moderator promenjen i vraćen.';
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 15.3 [-]: Izmeni turnir koji ne postoji
PRINT N'Test 15.3 [-]: Izmeni turnir Id=999 — očekivana greška';
DECLARE @Datum15_3 DATETIME = GETDATE();
BEGIN TRY
    EXEC api_win.TURNIR_IZMENI_ZAPOCNI
        @Id = 999, @Naziv = N'Test',
        @NagradniFond = 100, @Datum = @Datum15_3,
        @IdIgre = 1, @IdMod = 4;
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 15.4 [-]: Izmeni turnir — postavi NagradniFond na 0
PRINT N'Test 15.4 [-]: Izmeni turnir — NagradniFond=0 — očekivana greška';
BEGIN TRY
    EXEC api_win.TURNIR_IZMENI_ZAPOCNI
        @Id = 1, @Naziv = N'Prolecni Sah Turnir',
        @NagradniFond = 0, @Datum = '2024-03-20',
        @IdIgre = 1, @IdMod = 4;
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- ===================================================================
-- BLOK 16: UpravljajTurnirom.cs (btnPotvrdiBrisanje) → TURNIR_OBRISI
-- ===================================================================
PRINT N'';
PRINT N'--- BLOK 16: UpravljajTurnirom.cs (btnPotvrdiBrisanje) → TURNIR_OBRISI ---';

-- Test 16.1 [+]: Uspešno brisanje turnira 
PRINT N'Test 16.1 [+]: Briši turnir Letnji Sah Kup 2025 — očekivano: uspeh';
BEGIN TRY
    DECLARE @LId INT = (
        SELECT TOP 1 Id FROM impl.tblTurnir WHERE Naziv = N'Letnji Sah Kup 2025'
    );
    EXEC api_win.TURNIR_OBRISI @Id = @LId;
    PRINT N'  Turnir uspešno obrisan.';
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 16.2 [-]: Briši turnir koji ne postoji
PRINT N'Test 16.2 [-]: Briši turnir Id=999 — očekivana greška';
BEGIN TRY
    EXEC api_win.TURNIR_OBRISI @Id = 999;
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 16.3 [+]: Kaskadno brisanje — partije i učešća se brišu automatski
PRINT N'Test 16.3 [+]: Kaskadno brisanje — provjeri da su partije i učešća obrisani';
BEGIN TRY
    DECLARE @TestId INT;
    EXEC api_win.TURNIR_ZAPOCNI
        @Naziv = N'TestKaskada', @NagradniFond = 100,
        @Datum = '2025-12-31', @IdIgre = 1, @IdModeratora = 4,
        @NoviId = @TestId OUTPUT;

    EXEC api_win.TURNIR_DODAJ_PARTIJU
        @IdTurnira = @TestId, @RedniBroj = 1, @Trajanje = 30,
        @IdIgraca1 = 1, @IdIgraca2 = 2,
        @Poeni1 = 10, @Poeni2 = 5;

    EXEC api_win.TURNIR_EVIDENTIRAJ_UCESCE
        @IdTurnira = @TestId,
        @IdIgraca1 = 1, @Ukupno1 = 10,
        @IdIgraca2 = 2, @Ukupno2 = 5;

    DECLARE @P INT = (SELECT COUNT(*) FROM impl.tblPartija WHERE Id_turnira = @TestId);
    DECLARE @U INT = (SELECT COUNT(*) FROM impl.tblUcesce  WHERE Id_turnira = @TestId);
    PRINT N'  Pre brisanja — Partije: ' + CAST(@P AS NVARCHAR) + N', Učešća: ' + CAST(@U AS NVARCHAR);

    EXEC api_win.TURNIR_OBRISI @Id = @TestId;

    DECLARE @P2 INT = (SELECT COUNT(*) FROM impl.tblPartija WHERE Id_turnira = @TestId);
    DECLARE @U2 INT = (SELECT COUNT(*) FROM impl.tblUcesce  WHERE Id_turnira = @TestId);
    PRINT N'  Posle brisanja — Partije: ' + CAST(@P2 AS NVARCHAR)
          + N', Učešća: ' + CAST(@U2 AS NVARCHAR) + N' (kaskada ispravna).';
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

PRINT N'';
PRINT N'--- 13d završen ---';
GO
