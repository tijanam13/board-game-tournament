/*
**  PROJEKAT:   PRP - Programiranje repozitorijuma podataka
**              PRIMER: Turnir
**  DATOTEKA:   13a_Testovi_Prijava_Registracija.sql
**  OPIS:       Testovi za prijavu i registraciju korisnika.
**
**              BLOK 1 — Prijava.cs
**                Forma: korisnik upisuje kredencijale i klikne "Prijavi se"
**                Broker: ProveriKorisnika() → api_win.PRIJAVA_KORISNIKA
**                Nakon prijave:
**                  Igrac     → VratiIgraca()     → api_win.IGRAC_VRATI_PROFIL
**                  Moderator → VratiModeratora() → api_win.MODERATOR_VRATI_DETALJE
**                  Admin     → ništa extra
**
**              BLOK 2 — Registracija.cs
**                Forma: korisnik popunjava podatke i klikne "Registruj se"
**                Broker: RegistrujNovogClana() → api_win.CLAN_REGISTRACIJA
**
**  DATUM:      15.03.2026.
**  AUTORI:     Tijana Milosavljević 2022/0009 i Strahinja Mitov 2022/0022
**  MENTORI:    Prof. dr Saša D. Lazarević i Kristina S. Jovanović
**  LEGENDA:    [+] pozitivan ishod    [-] negativan ishod (očekivana greška)
*/

USE [turnir];
GO

PRINT N'';
PRINT N'==========================================';
PRINT N'  13a — TESTOVI: Prijava i Registracija';
PRINT N'==========================================';
PRINT N'';

-- ===============================================
-- BLOK 1: Prijava.cs → api_win.PRIJAVA_KORISNIKA
-- ===============================================
PRINT N'--- BLOK 1: Prijava.cs → PRIJAVA_KORISNIKA ---';

-- Test 1.1 [+]: Ispravna prijava — igrač
PRINT N'Test 1.1 [+]: Ispravna prijava igrača (marko.p / pass123)';
BEGIN TRY
    EXEC api_win.PRIJAVA_KORISNIKA
        @Username = N'marko.p',
        @Password = N'pass123';
    PRINT N'  Korisnik pronađen — sesija se otvara.';
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 1.2 [+]: Ispravna prijava — moderator
PRINT N'Test 1.2 [+]: Ispravna prijava moderatora (jelena.i / pass123)';
BEGIN TRY
    EXEC api_win.PRIJAVA_KORISNIKA
        @Username = N'jelena.i',
        @Password = N'pass123';
    PRINT N'  Moderator pronađen — sesija se otvara.';
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 1.3 [+]: Ispravna prijava — admin
PRINT N'Test 1.3 [+]: Ispravna prijava admina (tamara.m / admin123)';
BEGIN TRY
    EXEC api_win.PRIJAVA_KORISNIKA
        @Username = N'tamara.m',
        @Password = N'admin123';
    PRINT N'  Admin pronađen — sesija se otvara.';
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 1.4 [+]: Pogrešna lozinka
PRINT N'Test 1.4 [+]: Pogrešna lozinka — 0 redova (forma prikazuje poruku)';
BEGIN TRY
    EXEC api_win.PRIJAVA_KORISNIKA
        @Username = N'marko.p',
        @Password = N'pogresna_lozinka';
    PRINT N'  Rezultat: 0 redova — korisnik nije pronađen (ispravno ponašanje).';
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 1.5 [-]: Prazno korisničko ime
PRINT N'Test 1.5 [-]: Prazno korisničko ime — očekivana greška';
BEGIN TRY
    EXEC api_win.PRIJAVA_KORISNIKA
        @Username = N'',
        @Password = N'pass123';
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 1.6 [-]: Prazna lozinka
PRINT N'Test 1.6 [-]: Prazna lozinka — očekivana greška';
BEGIN TRY
    EXEC api_win.PRIJAVA_KORISNIKA
        @Username = N'marko.p',
        @Password = N'';
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- ====================================================
-- BLOK 2: Registracija.cs → api_win.CLAN_REGISTRACIJA
-- ====================================================
PRINT N'';
PRINT N'--- BLOK 2: Registracija.cs → CLAN_REGISTRACIJA ---';

-- Test 2.1 [+]: Registracija novog igrača
PRINT N'Test 2.1 [+]: Registracija igrača (Luka Jovic, luka.j)';
BEGIN TRY
    EXEC api_win.CLAN_REGISTRACIJA
        @Ime               = N'Luka',
        @Prezime           = N'Jovic',
        @BrojTelefona      = N'069-111-2233',
        @User              = N'luka.j',
        @Pass              = N'lozinka123',
        @Uloga             = N'Igrac',
        @SpecificniPodatak = N'Bronza';
    PRINT N'  Registracija uspešna.';
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 2.2 [+]: Registracija novog moderatora
PRINT N'Test 2.2 [+]: Registracija moderatora (Dragan Stojanovic, dragan.s)';
BEGIN TRY
    EXEC api_win.CLAN_REGISTRACIJA
        @Ime               = N'Dragan',
        @Prezime           = N'Stojanovic',
        @BrojTelefona      = N'069-222-3344',
        @User              = N'dragan.s',
        @Pass              = N'pass456',
        @Uloga             = N'Moderator',
        @SpecificniPodatak = N'CERT-2024-010';
    PRINT N'  Registracija uspešna.';
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 2.3 [-]: Korisničko ime već zauzeto
PRINT N'Test 2.3 [-]: Duplo korisničko ime (marko.p) — očekivana greška';
BEGIN TRY
    EXEC api_win.CLAN_REGISTRACIJA
        @Ime = N'Novi', @Prezime = N'Korisnik',
        @BrojTelefona = N'060-000-0001',
        @User = N'marko.p',
        @Pass = N'pass',
        @Uloga = N'Igrac',
        @SpecificniPodatak = N'Bronza';
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 2.4 [-]: Neispravna uloga
PRINT N'Test 2.4 [-]: Neispravna uloga Supervizor — očekivana greška';
BEGIN TRY
    EXEC api_win.CLAN_REGISTRACIJA
        @Ime = N'Test', @Prezime = N'Korisnik',
        @BrojTelefona = N'060-000-0002',
        @User = N'test.sup',
        @Pass = N'pass',
        @Uloga = N'Supervizor',
        @SpecificniPodatak = NULL;
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

-- Test 2.5 [-]: Moderator bez broja sertifikata
PRINT N'Test 2.5 [-]: Moderator bez broja sertifikata — očekivana greška';
BEGIN TRY
    EXEC api_win.CLAN_REGISTRACIJA
        @Ime = N'Bez', @Prezime = N'Sertifikata',
        @BrojTelefona = N'060-000-0003',
        @User = N'bez.sert',
        @Pass = N'pass',
        @Uloga = N'Moderator',
        @SpecificniPodatak = NULL;
END TRY
BEGIN CATCH
    PRINT N'  GREŠKA (' + CAST(ERROR_NUMBER() AS NVARCHAR) + N'): ' + ERROR_MESSAGE();
END CATCH;
GO

PRINT N'';
PRINT N'--- 13a završen ---';
GO
