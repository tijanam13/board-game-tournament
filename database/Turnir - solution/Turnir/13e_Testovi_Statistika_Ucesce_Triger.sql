/*
**  PROJEKAT:   PRP - Programiranje repozitorijuma podataka
**              PRIMER: Turnir
**  DATOTEKA:   13e_Testovi_Statistika_Triger.sql
**  OPIS:       Testovi za prikaz učešća, statistiku i triger.
**
**              BLOK 17 — PrikazUcescaIgraca.cs
**                Forma se otvara, učitava profil igrača sa učešćima.
**                Broker: VratiIgraca() → api_win.IGRAC_VRATI_PROFIL
**                (2 result seta: profil + lista učešća)
**
**              BLOK 18 — StatistikaIgraca.cs
**                Forma prikazuje 4 broja. Boja Procenat zavisi od vrednosti:
**                  > 50% → zelena,  > 0% → narandžasta,  0% → siva
**                Broker: VratiStatistikuIgraca() → api_win.IGRAC_VRATI_STATISTIKU
**
**              BLOK 19 — PrikazUcescaModeratora.cs
**                Forma prikazuje turnire koje vodi moderator.
**                Broker:
**                  VratiModeratora()        → api_win.MODERATOR_VRATI_DETALJE
**                  VratiTurnireModeratora() → api_win.TURNIRI_VRATI_ZA_MODERATORA
**
**              BLOK 20 — Triger impl.trgAzurirajPoeneIRang
**                Triger se okida automatski pri svakom DML-u na tblUcesce.
**                Ažurira Ostvareni_poeni i Rang u tblIgrac za sve igrače.
**                Pragovi ranga:
**                  [0,   100) → Bronza
**                  [100, 300) → Srebro
**                  [300, 600) → Zlato
**                  [600,1000) → Platina
**                  [1000, ∞)  → Dijamant
**
**              BLOK 21 — Finalni pregled stanja baze
**                Svi api_win pogledi + impl.tblErrorLog
**
**  DATUM:      15.03.2026.
**  AUTORI:     Tijana Milosavljević 2022/0009 i Strahinja Mitov 2022/0022
**  MENTORI:    Prof. dr Saša D. Lazarević i Kristina S. Jovanović
**  LEGENDA:    [+] pozitivan ishod    [-] negativan ishod (očekivana greška)
*/

USE [turnir];
GO

PRINT N'';
PRINT N'===============================================';
PRINT N'  13e — TESTOVI: Statistika, Učešće i Triger';
PRINT N'===============================================';
PRINT N'';

-- ============================================================
-- BLOK 17: PrikazUcescaIgraca.cs → api_win.IGRAC_VRATI_PROFIL
-- ============================================================
PRINT N'--- BLOK 17: PrikazUcescaIgraca.cs → IGRAC_VRATI_PROFIL ---';

-- Test 17.1 [+]: Profil igrača Id=1 — ima više učešća
PRINT N'Test 17.1 [+]: Profil igrača Id=1 (Marko) — profil + lista učešća';
BEGIN TRY
    EXEC api_win.IGRAC_VRATI_PROFIL @IdIgraca = 1;
    PRINT N'  Profil i učešća učitani.';
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 17.2 [+]: Profil igrača Id=2 
PRINT N'Test 17.2 [+]: Profil igrača Id=2 (Ana) — profil + lista učešća';
BEGIN TRY
    EXEC api_win.IGRAC_VRATI_PROFIL @IdIgraca = 2;
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 17.3 [-]: Profil igrača koji ne postoji
PRINT N'Test 17.3 [-]: Profil igrača Id=999 — očekivana greška';
BEGIN TRY
    EXEC api_win.IGRAC_VRATI_PROFIL @IdIgraca = 999;
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- ==============================================================
-- BLOK 18: StatistikaIgraca.cs → api_win.IGRAC_VRATI_STATISTIKU
-- ==============================================================
PRINT N'';
PRINT N'--- BLOK 18: StatistikaIgraca.cs → IGRAC_VRATI_STATISTIKU ---';

-- Test 18.1 [+]: Statistika igrača Id=1 — 50% pobeda 
PRINT N'Test 18.1 [+]: Statistika Id=1 (Marko) — > 50% pobeda, zelena boja';
BEGIN TRY
    EXEC api_win.IGRAC_VRATI_STATISTIKU @IdIgraca = 1;
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 18.2 [+]: Statistika igrača Id=2 — delimičan procenat
PRINT N'Test 18.2 [+]: Statistika Id=2 (Ana) — delimičan procenat, narandžasta boja';
BEGIN TRY
    EXEC api_win.IGRAC_VRATI_STATISTIKU @IdIgraca = 2;
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 18.3 [+]: Statistika igrača Id=3 — 0 pobeda 
PRINT N'Test 18.3 [+]: Statistika Id=3 (Stefan) — 0 pobeda, siva boja';
BEGIN TRY
    EXEC api_win.IGRAC_VRATI_STATISTIKU @IdIgraca = 3;
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 18.4 [-]: Statistika igrača koji ne postoji
PRINT N'Test 18.4 [-]: Statistika Id=999 — očekivana greška';
BEGIN TRY
    EXEC api_win.IGRAC_VRATI_STATISTIKU @IdIgraca = 999;
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- ===========================================================================================
-- BLOK 19: PrikazUcescaModeratora.cs → MODERATOR_VRATI_DETALJE + TURNIRI_VRATI_ZA_MODERATORA
-- ===========================================================================================
PRINT N'';
PRINT N'--- BLOK 19: PrikazUcescaModeratora.cs → MODERATOR_VRATI_DETALJE + TURNIRI ---';

-- Test 19.1 [+]: Detalji moderatora Id=4
PRINT N'Test 19.1 [+]: Vrati detalje moderatora Id=4 (Jelena Ivanovic)';
BEGIN TRY
    EXEC api_win.MODERATOR_VRATI_DETALJE @Id = 4;
    PRINT N'  Detalji učitani.';
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 19.2 [+]: Turniri moderatora Id=4 — vodi 2 turnira
PRINT N'Test 19.2 [+]: Turniri moderatora Id=4 — očekivano: 2 turnira';
BEGIN TRY
    EXEC api_win.TURNIRI_VRATI_ZA_MODERATORA @ModId = 4;
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 19.3 [+]: Turniri moderatora Id=5 — vodi 1 turnir
PRINT N'Test 19.3 [+]: Turniri moderatora Id=5 — očekivano: 1 turnir';
BEGIN TRY
    EXEC api_win.TURNIRI_VRATI_ZA_MODERATORA @ModId = 5;
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 19.4 [-]: Detalji moderatora koji ne postoji
PRINT N'Test 19.4 [-]: Detalji moderatora Id=999 — očekivana greška';
BEGIN TRY
    EXEC api_win.MODERATOR_VRATI_DETALJE @Id = 999;
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 19.5 [-]: Turniri moderatora koji ne postoji
PRINT N'Test 19.5 [-]: Turniri moderatora Id=999 — očekivana greška';
BEGIN TRY
    EXEC api_win.TURNIRI_VRATI_ZA_MODERATORA @ModId = 999;
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- ===========================================
-- BLOK 20: Triger impl.trgAzurirajPoeneIRang
-- ===========================================
PRINT N'';
PRINT N'--- BLOK 20: Triger impl.trgAzurirajPoeneIRang ---';

-- Stanje pre testova
PRINT N'Stanje pre — poeni i rang svih igrača:';
SELECT c.Ime + N' ' + c.Prezime AS Igrac, i.Ostvareni_poeni, i.Rang
FROM impl.tblIgrac i JOIN impl.tblClan c ON c.Id = i.Id_clana
ORDER BY i.Ostvareni_poeni DESC;
GO

-- Test 20.1 [+]: INSERT - triger povećava poene i menja rang
PRINT N'Test 20.1 [+]: INSERT učešće igrača Id=3 (+120 poena) → rang Bronza→Srebro';
BEGIN TRY
    INSERT INTO impl.tblUcesce (Id_turnira, Id_igraca, Ukupan_broj_poena, Plasman)
    VALUES (1, 3, 120.00, N'Gubitnik');

    SELECT c.Ime, i.Ostvareni_poeni, i.Rang AS NovRang
    FROM impl.tblIgrac i JOIN impl.tblClan c ON c.Id = i.Id_clana
    WHERE i.Id_clana = 3;
    PRINT N'  Triger ažurirao poene i rang (očekivano: Srebro).';
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 20.2 [+]: UPDATE - triger menja rang na Platina
PRINT N'Test 20.2 [+]: UPDATE učešće igrača Id=1 na 600 poena → rang Platina';
BEGIN TRY
    UPDATE impl.tblUcesce
    SET Ukupan_broj_poena = 600.00
    WHERE Id_turnira = 1 AND Id_igraca = 1;

    SELECT c.Ime, i.Ostvareni_poeni, i.Rang
    FROM impl.tblIgrac i JOIN impl.tblClan c ON c.Id = i.Id_clana
    WHERE i.Id_clana = 1;
    PRINT N'  Triger ažurirao rang (očekivano: Platina).';

    UPDATE impl.tblUcesce
    SET Ukupan_broj_poena = 120.00
    WHERE Id_turnira = 1 AND Id_igraca = 1;
    PRINT N'  Originalna vrednost vraćena.';
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 20.3 [+]: DELETE - triger smanjuje poene nazad
PRINT N'Test 20.3 [+]: DELETE učešće igrača Id=3 → poeni nazad, rang Bronza';
BEGIN TRY
    DELETE FROM impl.tblUcesce WHERE Id_turnira = 1 AND Id_igraca = 3;

    SELECT c.Ime, i.Ostvareni_poeni, i.Rang
    FROM impl.tblIgrac i JOIN impl.tblClan c ON c.Id = i.Id_clana
    WHERE i.Id_clana = 3;
    PRINT N'  Triger smanjio poene (očekivano: Bronza).';
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 20.4 [+]: INSERT set podataka — triger radi za sve igrače odjednom
PRINT N'Test 20.4 [+]: INSERT više redova odjednom → triger ažurira sve igrače';
BEGIN TRY
    DECLARE @SetTId INT;
    EXEC api_win.TURNIR_ZAPOCNI
        @Naziv = N'SetTest', @NagradniFond = 500,
        @Datum = '2025-11-01', @IdIgre = 1, @IdModeratora = 5,
        @NoviId = @SetTId OUTPUT;

    INSERT INTO impl.tblUcesce (Id_turnira, Id_igraca, Ukupan_broj_poena, Plasman)
    VALUES
        (@SetTId, 2, 80.00, N'Pobednik'),
        (@SetTId, 3, 40.00, N'Gubitnik');

    PRINT N'  2 učešća umetnut odjednom — triger okida jednom za ceo set.';

    SELECT c.Ime, i.Ostvareni_poeni, i.Rang
    FROM impl.tblIgrac i JOIN impl.tblClan c ON c.Id = i.Id_clana
    WHERE i.Id_clana IN (2, 3);
    PRINT N'  Triger ažurirao oba igrača ispravno.';

    EXEC api_win.TURNIR_OBRISI @Id = @SetTId;
    PRINT N'  Test turnir obrisan.';
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- =====================================
-- BLOK 21: Finalni pregled stanja baze
-- =====================================
PRINT N'';
PRINT N'--- BLOK 21: FINALNI PREGLED STANJA BAZE ---';

PRINT N'api_win.VW_IGRACI_LISTA:';
SELECT * FROM api_win.VW_IGRACI_LISTA ORDER BY Id;
GO

PRINT N'api_win.VW_MODERATORI_LISTA:';
SELECT * FROM api_win.VW_MODERATORI_LISTA ORDER BY Id;
GO

PRINT N'api_win.VW_TURNIRI_PRIKAZ:';
SELECT * FROM api_win.VW_TURNIRI_PRIKAZ ORDER BY Id;
GO

PRINT N'api_win.VW_SVE_IGRE_TABELA:';
SELECT * FROM api_win.VW_SVE_IGRE_TABELA ORDER BY Id;
GO

PRINT N'impl.tblErrorLog (poslednjih 20 grešaka):';
SELECT TOP 20
    LogId, ErrorNumber, ErrorMessage, ProcedureName, LogDate
FROM impl.tblErrorLog
ORDER BY LogDate DESC;
GO

PRINT N'';
PRINT N'--- 13e završen ---';
GO
