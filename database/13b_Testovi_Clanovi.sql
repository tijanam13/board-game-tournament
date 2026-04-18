/*
**  PROJEKAT:   PRP - Programiranje repozitorijuma podataka
**              PRIMER: Turnir
**  DATOTEKA:   13b_Testovi_Clanovi.sql
**  OPIS:       Testovi za upravljanje članovima.
**
**              BLOK 3 — DodajClana.cs
**                Forma: admin dodaje člana sa ili bez korisničkog naloga
**                Broker: SacuvajSveobuhvatnoClana() → api_win.CLAN_DODAJ_KOMPLETNO
**
**              BLOK 4 — PrikazClanova.cs
**                Forma: prikaz lista svih članova, klick Upravljaj
**                Broker:
**                  VratiAdmineZaPrikaz()     → api_win.ADMIN_VRATI_LISTU
**                  VratiModeratoreZaPrikaz() → api_win.MODERATOR_VRATI_LISTU
**                  VratiIgraceZaPrikaz()     → api_win.IGRAC_VRATI_LISTU
**                  VratiKorisnikaPoClanu()   → api_win.KORISNIK_VRATI_PO_CLANU
**
**              BLOK 5 — UpravljajClanom.cs (Load)
**                Forma se otvara, proverava aktivnost, puni spec. polje
**                Broker:
**                  ImaAktivnost()         → api_win.CLAN_PROVERI_AKTIVNOST
**                  VratiSpecificnePodatke()→ api_win.CLAN_VRATI_SPECIFIKACIJU
**
**              BLOK 6 — UpravljajClanom.cs (btnSacuvaj)
**                Broker: IzmeniClanaKompletno() → api_win.CLAN_IZMENI_KOMPLETNO
**
**              BLOK 7 — UpravljajClanom.cs (btnPotvrdiBrisanje)
**                Broker: ObrisiClana() → api_win.CLAN_OBRISI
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
PRINT N'  13b — TESTOVI: Upravljanje članovima';
PRINT N'=========================================';
PRINT N'';

-- =====================================================
-- BLOK 3: DodajClana.cs → api_win.CLAN_DODAJ_KOMPLETNO
-- =====================================================
PRINT N'--- BLOK 3: DodajClana.cs → CLAN_DODAJ_KOMPLETNO ---';

-- Test 3.1 [+]: Admin dodaje igrača SA korisničkim nalogom
PRINT N'Test 3.1 [+]: Dodaj igrača sa nalogom (Petar Lazic)';
BEGIN TRY
    DECLARE @KorIme3_1 NVARCHAR(50) = N'petar.l.' + CAST(DATEPART(SECOND, GETDATE()) AS NVARCHAR);
    EXEC api_win.CLAN_DODAJ_KOMPLETNO
        @Ime = N'Petar', @Prezime = N'Lazic',
        @Telefon = N'069-400-5000', @Datum = '2024-03-10',
        @Uloga = N'Igrac', @Spec = N'Bronza',
        @User = @KorIme3_1, @Pass = N'petar123';
    PRINT N'  Dodavanje uspešno.';
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 3.2 [+]: Admin dodaje igrača BEZ korisničkog naloga
PRINT N'Test 3.2 [+]: Dodaj igrača bez korisničkog naloga (Nikola Nikic)';
BEGIN TRY
    EXEC api_win.CLAN_DODAJ_KOMPLETNO
        @Ime = N'Nikola', @Prezime = N'Nikic',
        @Telefon = N'069-500-6000', @Datum = '2024-04-01',
        @Uloga = N'Igrac', @Spec = N'Bronza',
        @User = N'nikola.nikic.beznal', @Pass = N'pass';
    PRINT N'  Dodavanje uspešno.';
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 3.3 [+]: Admin dodaje admina sa nalogom
PRINT N'Test 3.3 [+]: Dodaj admina sa nalogom (Jovana Radovic)';
BEGIN TRY
    DECLARE @KorIme3_3 NVARCHAR(50) = N'jovana.r.' + CAST(DATEPART(MILLISECOND, GETDATE()) AS NVARCHAR);
    EXEC api_win.CLAN_DODAJ_KOMPLETNO
        @Ime = N'Jovana', @Prezime = N'Radovic',
        @Telefon = N'069-600-7000', @Datum = '2024-05-01',
        @Uloga = N'Admin', @Spec = N'UGV-2024-099',
        @User = @KorIme3_3, @Pass = N'admin789';
    PRINT N'  Dodavanje uspešno.';
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 3.4 [-]: Prazno ime člana
PRINT N'Test 3.4 [-]: Prazno ime člana — očekivana greška';
DECLARE @Datum3_4 DATETIME = GETDATE();
BEGIN TRY
    EXEC api_win.CLAN_DODAJ_KOMPLETNO
        @Ime = N'', @Prezime = N'Test',
        @Telefon = N'060-000-0010', @Datum = @Datum3_4,
        @Uloga = N'Igrac', @Spec = N'Bronza',
        @User = N'prazno.ime', @Pass = N'pass';
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 3.5 [-]: Duplo korisničko ime
PRINT N'Test 3.5 [-]: Duplo korisničko ime (marko.p) — očekivana greška';
DECLARE @Datum3_5 DATETIME = GETDATE();
BEGIN TRY
    EXEC api_win.CLAN_DODAJ_KOMPLETNO
        @Ime = N'Dupli', @Prezime = N'Korisnik',
        @Telefon = N'060-000-0011', @Datum = @Datum3_5,
        @Uloga = N'Igrac', @Spec = N'Bronza',
        @User = N'marko.p', @Pass = N'pass';
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 3.6 [-]: Admin bez broja ugovora
PRINT N'Test 3.6 [-]: Admin bez broja ugovora (@Spec=NULL) — očekivana greška';
DECLARE @Datum3_6 DATETIME = GETDATE();
BEGIN TRY
    EXEC api_win.CLAN_DODAJ_KOMPLETNO
        @Ime = N'Admin', @Prezime = N'BezUgovora',
        @Telefon = N'060-000-0012', @Datum = @Datum3_6,
        @Uloga = N'Admin', @Spec = NULL,
        @User = N'admin.bezugovora', @Pass = N'pass';
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- ======================================================================
-- BLOK 4: PrikazClanova.cs → učitavanje lista i KORISNIK_VRATI_PO_CLANU
-- ======================================================================
PRINT N'';
PRINT N'--- BLOK 4: PrikazClanova.cs → liste i KORISNIK_VRATI_PO_CLANU ---';

-- Test 4.1 [+]: Učitaj listu administratora 
PRINT N'Test 4.1 [+]: Učitaj listu administratora';
BEGIN TRY
    EXEC api_win.ADMIN_VRATI_LISTU;
    PRINT N'  Lista administratora učitana.';
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 4.2 [+]: Učitaj listu moderatora 
PRINT N'Test 4.2 [+]: Učitaj listu moderatora';
BEGIN TRY
    EXEC api_win.MODERATOR_VRATI_LISTU;
    PRINT N'  Lista moderatora učitana.';
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 4.3 [+]: Učitaj listu igrača
PRINT N'Test 4.3 [+]: Učitaj listu igrača';
BEGIN TRY
    EXEC api_win.IGRAC_VRATI_LISTU;
    PRINT N'  Lista igrača učitana.';
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 4.4 [+]: Klick Upravljaj → učitaj korisnika Id=1 
PRINT N'Test 4.4 [+]: Vrati korisnika po članu Id=1 (Marko)';
BEGIN TRY
    EXEC api_win.KORISNIK_VRATI_PO_CLANU @ClanId = 1;
    PRINT N'  Korisnički nalog učitan.';
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 4.5 [-]: Vrati korisnika za nepostojećeg člana
PRINT N'Test 4.5 [-]: Vrati korisnika po članu Id=999 — očekivana greška';
BEGIN TRY
    EXEC api_win.KORISNIK_VRATI_PO_CLANU @ClanId = 999;
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- ============================================================================
-- BLOK 5: UpravljajClanom.cs (Load) → PROVERI_AKTIVNOST + VRATI_SPECIFIKACIJU
-- ============================================================================
PRINT N'';
PRINT N'--- BLOK 5: UpravljajClanom.cs (Load) → PROVERI_AKTIVNOST + VRATI_SPECIFIKACIJU ---';

-- Test 5.1 [+]: Igrač IMA učešća → uloga zaključana u formi
PRINT N'Test 5.1 [+]: Proveri aktivnost igrača Id=1 (ima učešća) — očekivano: true';
BEGIN TRY
    EXEC api_win.CLAN_PROVERI_AKTIVNOST @ClanId = 1, @Uloga = N'Igrac';
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 5.2 [+]: Moderator VODI turnire → uloga zaključana
PRINT N'Test 5.2 [+]: Proveri aktivnost moderatora Id=4 (vodi turnire) — očekivano: true';
BEGIN TRY
    EXEC api_win.CLAN_PROVERI_AKTIVNOST @ClanId = 4, @Uloga = N'Moderator';
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 5.3 [+]: Specijalni podatak igrača → Rang + Poeni
PRINT N'Test 5.3 [+]: Spec. podatak igrača Id=1 — očekivano: Rang, Poeni';
BEGIN TRY
    EXEC api_win.CLAN_VRATI_SPECIFIKACIJU @ClanId = 1, @Uloga = N'Igrac';
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 5.4 [+]: Specijalni podatak moderatora → BrojSertifikata
PRINT N'Test 5.4 [+]: Spec. podatak moderatora Id=4 — očekivano: BrojSertifikata';
BEGIN TRY
    EXEC api_win.CLAN_VRATI_SPECIFIKACIJU @ClanId = 4, @Uloga = N'Moderator';
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 5.5 [+]: Specijalni podatak admina → BrojUgovora
PRINT N'Test 5.5 [+]: Spec. podatak admina Id=6 — očekivano: BrojUgovora';
BEGIN TRY
    EXEC api_win.CLAN_VRATI_SPECIFIKACIJU @ClanId = 6, @Uloga = N'Admin';
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 5.6 [-]: Spec. podatak za nepostojećeg člana
PRINT N'Test 5.6 [-]: Spec. podatak za Id=999 — očekivana greška';
BEGIN TRY
    EXEC api_win.CLAN_VRATI_SPECIFIKACIJU @ClanId = 999, @Uloga = N'Igrac';
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- ================================================================
-- BLOK 6: UpravljajClanom.cs (btnSacuvaj) → CLAN_IZMENI_KOMPLETNO
-- ================================================================
PRINT N'';
PRINT N'--- BLOK 6: UpravljajClanom.cs (btnSacuvaj) → CLAN_IZMENI_KOMPLETNO ---';

-- Test 6.1 [+]: Izmena telefona i lozinke igrača
PRINT N'Test 6.1 [+]: Izmeni telefon i lozinku igraču Id=1 — očekivano: uspeh';
BEGIN TRY
    EXEC api_win.CLAN_IZMENI_KOMPLETNO
        @IdClana = 1,
        @Ime = N'Marko', @Prezime = N'Petrovic',
        @Telefon = N'060-999-8888', @Datum = '2023-01-10',
        @KorisnickoIme = N'marko.p', @Lozinka = N'novaLozinka123',
        @NovaUloga = N'Igrac', @SpecPodatak = NULL;
    PRINT N'  Izmena uspešna.';
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 6.2 [+]: Izmena broja sertifikata moderatora
PRINT N'Test 6.2 [+]: Izmeni broj sertifikata moderatoru Id=4 — očekivano: uspeh';
BEGIN TRY
    EXEC api_win.CLAN_IZMENI_KOMPLETNO
        @IdClana = 4,
        @Ime = N'Jelena', @Prezime = N'Ivanovic',
        @Telefon = N'069-444-5555', @Datum = '2022-06-01',
        @KorisnickoIme = N'jelena.i', @Lozinka = N'pass123',
        @NovaUloga = N'Moderator', @SpecPodatak = N'CERT-2024-001-NOVO';
    PRINT N'  Izmena uspešna.';
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 6.3 [+]: Izmena broja ugovora admina
PRINT N'Test 6.3 [+]: Izmeni broj ugovora adminu Id=6 — očekivano: uspeh';
BEGIN TRY
    EXEC api_win.CLAN_IZMENI_KOMPLETNO
        @IdClana = 6,
        @Ime = N'Tamara', @Prezime = N'Markovic',
        @Telefon = N'069-666-7777', @Datum = '2021-09-15',
        @KorisnickoIme = N'tamara.m', @Lozinka = N'admin123',
        @NovaUloga = N'Admin', @SpecPodatak = N'UGV-2024-001-NOVO';
    PRINT N'  Izmena uspešna.';
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 6.4 [-]: Promena uloge igraču koji ima učešća
PRINT N'Test 6.4 [-]: Promeni ulogu igraču Id=1 koji ima učešća — očekivana greška';
BEGIN TRY
    EXEC api_win.CLAN_IZMENI_KOMPLETNO
        @IdClana = 1,
        @Ime = N'Marko', @Prezime = N'Petrovic',
        @Telefon = N'060-999-8888', @Datum = '2023-01-10',
        @KorisnickoIme = N'marko.p', @Lozinka = N'novaLozinka123',
        @NovaUloga = N'Moderator', @SpecPodatak = N'CERT-NOVI';
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 6.5 [-]: Promena uloge moderatoru koji vodi turnire
PRINT N'Test 6.5 [-]: Promeni ulogu moderatoru Id=4 koji vodi turnire — očekivana greška';
BEGIN TRY
    EXEC api_win.CLAN_IZMENI_KOMPLETNO
        @IdClana = 4,
        @Ime = N'Jelena', @Prezime = N'Ivanovic',
        @Telefon = N'069-444-5555', @Datum = '2022-06-01',
        @KorisnickoIme = N'jelena.i', @Lozinka = N'pass123',
        @NovaUloga = N'Igrac', @SpecPodatak = NULL;
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- ==============================================================
-- BLOK 7: UpravljajClanom.cs (btnPotvrdiBrisanje) → CLAN_OBRISI
-- ==============================================================
PRINT N'';
PRINT N'--- BLOK 7: UpravljajClanom.cs (btnPotvrdiBrisanje) → CLAN_OBRISI ---';

-- Test 7.1 [-]: Briši igrača koji ima učešća
PRINT N'Test 7.1 [-]: Briši igrača Id=1 koji ima učešća — očekivana greška';
BEGIN TRY
    EXEC api_win.CLAN_OBRISI @ClanId = 1;
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 7.2 [-]: Briši moderatora koji vodi turnire
PRINT N'Test 7.2 [-]: Briši moderatora Id=4 koji vodi turnire — očekivana greška';
BEGIN TRY
    EXEC api_win.CLAN_OBRISI @ClanId = 4;
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 7.3 [+]: Uspešno brisanje člana bez aktivnosti
PRINT N'Test 7.3 [+]: Briši člana bez aktivnosti — kreiranje pa brisanje';
DECLARE @TmpId   INT;
DECLARE @TmpDat  DATETIME = '2024-01-01';
DECLARE @TmpUser NVARCHAR(50) = N'privremeni.' + CAST(DATEPART(MILLISECOND, GETDATE()) AS NVARCHAR);
BEGIN TRY
    EXEC api_win.CLAN_DODAJ_KOMPLETNO
        @Ime = N'Privremeni', @Prezime = N'Clan',
        @Telefon = N'000-000-0000', @Datum = @TmpDat,
        @Uloga = N'Igrac', @Spec = N'Bronza',
        @User = @TmpUser, @Pass = N'pass';

    SELECT @TmpId = Id_clana FROM impl.tblKorisnik
    WHERE Korisnicko_ime = @TmpUser;

    PRINT N'  Privremeni član kreiran, Id: ' + CAST(@TmpId AS NVARCHAR);

    EXEC api_win.CLAN_OBRISI @ClanId = @TmpId;
    PRINT N'  Brisanje uspešno.';
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

PRINT N'';
PRINT N'--- 13b završen ---';
GO
