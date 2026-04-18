/*
**  PROJEKAT:   PRP - Programiranje repozitorijuma podataka
**              PRIMER: Turnir
**  DATOTEKA:   13c_Testovi_Igre.sql
**  OPIS:       Testovi za upravljanje igrama.
**
**              BLOK 8 — PrikazIgara.cs
**                Forma se otvara i puni DataGridView igrama.
**                DodajIgru i UpravljajIgrom pune ComboBox.
**                Broker:
**                  VratiSveIgreZaPrikaz() → SELECT * FROM api_win.VW_SVE_IGRE_TABELA
**                  VratiSveIgre()         → SELECT ... FROM api_win.VW_IGRE
**
**              BLOK 9 — DodajIgru.cs (btnSacuvaj)
**                Forma: korisnik unosi naziv i kategoriju,
**                       checkEkspanzija određuje da li ima osnovnu igru.
**                Broker: SacuvajIgru() → api_win.IGRA_SACUVAJ
**
**              BLOK 10 — UpravljajIgrom.cs (btnZelimDaPromenim + btnPotvrdi)
**                Forma: korisnik bira igru, klikne Želim da promenim,
**                       menja podatke i klikne Potvrdi (Sačuvaj izmene).
**                Broker: IzmeniIgru() → api_win.IGRA_IZMENI
**
**              BLOK 11 — UpravljajIgrom.cs (btnZelimDaObrisem + btnPotvrdi)
**                Forma: korisnik bira igru i klikne Potvrdi brisanje.
**                Broker: ObrisiIgru() → api_win.IGRA_OBRISI
**
**  DATUM:      15.03.2026.
**  AUTORI:     Tijana Milosavljević 2022/0009 i Strahinja Mitov 2022/0022
**  MENTORI:    Prof. dr Saša D. Lazarević i Kristina S. Jovanović
**  LEGENDA:    [+] pozitivan ishod    [-] negativan ishod (očekivana greška)
*/

USE [turnir];
GO

PRINT N'';
PRINT N'======================================';
PRINT N'  13c — TESTOVI: Upravljanje igrama';
PRINT N'======================================';
PRINT N'';

-- ======================================================
-- BLOK 8: PrikazIgara.cs → VW_SVE_IGRE_TABELA + VW_IGRE
-- ======================================================
PRINT N'--- BLOK 8: PrikazIgara.cs → VW_SVE_IGRE_TABELA i VW_IGRE ---';

-- Test 8.1 [+]: Prikaz svih igara u DataGridView
PRINT N'Test 8.1 [+]: Prikaz igara u tabeli (VW_SVE_IGRE_TABELA)';
SELECT * FROM api_win.VW_SVE_IGRE_TABELA ORDER BY Id;
GO

-- Test 8.2 [+]: Lista igara za ComboBox 
PRINT N'Test 8.2 [+]: Igre za ComboBox (VW_IGRE)';
SELECT Id, Naziv, Kategorija FROM api_win.VW_IGRE ORDER BY Id;
GO

-- =============================================
-- BLOK 9: DodajIgru.cs → api_win.IGRA_SACUVAJ
-- =============================================
PRINT N'';
PRINT N'--- BLOK 9: DodajIgru.cs → IGRA_SACUVAJ ---';

-- Test 9.1 [+]: Dodaj novu osnovnu igru 
PRINT N'Test 9.1 [+]: Dodaj igru Risk (osnovna, bez OsnovnaIgra)';
BEGIN TRY
    EXEC api_win.IGRA_SACUVAJ
        @Naziv = N'Risk',
        @Kategorija = N'Strategija',
        @IdOsnovne = NULL;
    PRINT N'  Igra dodata.';
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 9.2 [+]: Dodaj ekspanziju 
PRINT N'Test 9.2 [+]: Dodaj ekspanziju Risk: Azija (osnovna = Risk)';
BEGIN TRY
    DECLARE @RiskId INT = (SELECT Id FROM impl.tblIgra WHERE Naziv = N'Risk');
    EXEC api_win.IGRA_SACUVAJ
        @Naziv = N'Risk: Azija',
        @Kategorija = N'Strategija',
        @IdOsnovne = @RiskId;
    PRINT N'  Ekspanzija dodata.';
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 9.3 [+]: Dodaj igru bez kategorije 
PRINT N'Test 9.3 [+]: Dodaj igru bez kategorije (Džungla)';
BEGIN TRY
    EXEC api_win.IGRA_SACUVAJ
        @Naziv = N'Džungla',
        @Kategorija = N'',
        @IdOsnovne = NULL;
    PRINT N'  Igra dodata bez kategorije.';
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 9.4 [-]: Prazno ime igre 
PRINT N'Test 9.4 [-]: Prazno ime igre — očekivana greška';
BEGIN TRY
    EXEC api_win.IGRA_SACUVAJ
        @Naziv = N'',
        @Kategorija = N'Test',
        @IdOsnovne = NULL;
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 9.5 [-]: Dupli naziv igre 
PRINT N'Test 9.5 [-]: Dupli naziv igre (Šah) — očekivana greška';
BEGIN TRY
    EXEC api_win.IGRA_SACUVAJ
        @Naziv = N'Šah',
        @Kategorija = N'Strategija',
        @IdOsnovne = NULL;
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- =================================================
-- BLOK 10: UpravljajIgrom.cs → api_win.IGRA_IZMENI
-- =================================================
PRINT N'';
PRINT N'--- BLOK 10: UpravljajIgrom.cs (Izmeni) → IGRA_IZMENI ---';

-- Test 10.1 [+]: Izmena naziva igre
PRINT N'Test 10.1 [+]: Izmeni naziv Risk → Risk Deluxe';
BEGIN TRY
    DECLARE @RiskId INT = (SELECT Id FROM impl.tblIgra WHERE Naziv = N'Risk');
    EXEC api_win.IGRA_IZMENI
        @Id = @RiskId,
        @Naziv = N'Risk Deluxe',
        @Kategorija = N'Strategija',
        @IdOsnovne = NULL;
    PRINT N'  Izmena uspešna.';
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 10.2 [+]: Izmena kategorije igre
PRINT N'Test 10.2 [+]: Izmeni kategoriju igre Džungla (→ Porodična igra)';
BEGIN TRY
    DECLARE @DzId INT = (SELECT Id FROM impl.tblIgra WHERE Naziv = N'Džungla');
    EXEC api_win.IGRA_IZMENI
        @Id = @DzId,
        @Naziv = N'Džungla',
        @Kategorija = N'Porodična igra',
        @IdOsnovne = NULL;
    PRINT N'  Izmena uspešna.';
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 10.3 [+]: Ekspanzija postaje osnovna igra 
PRINT N'Test 10.3 [+]: Risk: Azija postaje osnovna igra (ukloni IdOsnovne)';
BEGIN TRY
    DECLARE @AzId INT = (SELECT Id FROM impl.tblIgra WHERE Naziv = N'Risk: Azija');
    EXEC api_win.IGRA_IZMENI
        @Id = @AzId,
        @Naziv = N'Risk: Azija',
        @Kategorija = N'Strategija',
        @IdOsnovne = NULL;
    PRINT N'  Izmena uspešna — sada je osnovna igra.';
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 10.4 [-]: Izmena igre koja ne postoji
PRINT N'Test 10.4 [-]: Izmeni igru Id=999 — očekivana greška';
BEGIN TRY
    EXEC api_win.IGRA_IZMENI
        @Id = 999,
        @Naziv = N'Nepostojeca',
        @Kategorija = N'Test',
        @IdOsnovne = NULL;
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- =================================================
-- BLOK 11: UpravljajIgrom.cs → api_win.IGRA_OBRISI
-- =================================================
PRINT N'';
PRINT N'--- BLOK 11: UpravljajIgrom.cs (Obriši) → IGRA_OBRISI ---';

-- Test 11.1 [-]: Briši igru koja ima ekspanzije 
PRINT N'Test 11.1 [-]: Briši Šah (ima ekspanziju Blitz Šah) — očekivana greška';
BEGIN TRY
    EXEC api_win.IGRA_OBRISI @Id = 1;
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 11.2 [-]: Briši igru koja se koristi u turniru 
PRINT N'Test 11.2 [-]: Briši Monopoly (korišćena u turniru) — očekivana greška';
BEGIN TRY
    EXEC api_win.IGRA_OBRISI @Id = 3;
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 11.3 [-]: Briši igru koja ne postoji
PRINT N'Test 11.3 [-]: Briši igru Id=999 — očekivana greška';
BEGIN TRY
    EXEC api_win.IGRA_OBRISI @Id = 999;
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 11.4 [+]: Uspešno brisanje igara koje nemaju veze
PRINT N'Test 11.4 [+]: Briši Risk Deluxe, Risk: Azija i Džungla (bez veza)';
BEGIN TRY
    DECLARE @Id1 INT = (SELECT Id FROM impl.tblIgra WHERE Naziv = N'Risk: Azija');
    DECLARE @Id2 INT = (SELECT Id FROM impl.tblIgra WHERE Naziv = N'Risk Deluxe');
    DECLARE @Id3 INT = (SELECT Id FROM impl.tblIgra WHERE Naziv = N'Džungla');
    IF @Id1 IS NOT NULL BEGIN EXEC api_win.IGRA_OBRISI @Id = @Id1; PRINT N'  Risk: Azija obrisana.'; END
    IF @Id2 IS NOT NULL BEGIN EXEC api_win.IGRA_OBRISI @Id = @Id2; PRINT N'  Risk Deluxe obrisana.'; END
    IF @Id3 IS NOT NULL BEGIN EXEC api_win.IGRA_OBRISI @Id = @Id3; PRINT N'  Džungla obrisana.'; END
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

PRINT N'';
PRINT N'--- 13c završen ---';
GO
