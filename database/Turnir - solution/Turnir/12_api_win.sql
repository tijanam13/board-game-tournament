/*
**  PROJEKAT:   PRP - Programiranje repozitorijuma podataka
**              PRIMER: Turnir
**  DATOTEKA:   12_api_win.sql
**  OPIS:       Kreiranje kompletnog api_win sloja.
**              Sve procedure su tanki omotači (thin wrappers) nad spec slojem.
**              api_win sloj ne sadrži poslovnu logiku, ona ostaje u spec/impl.
**              Izlaže se isključivo aplikaciji Application WIN
**              (AppRole::DataProviderWin, User::AppUser).
**
**              POGLEDI:
**                api_win.VW_IGRE               → igre za ComboBox
**                api_win.VW_SVE_IGRE_TABELA    → igre za DataGridView
**                api_win.VW_IGRACI_LISTA       → igrači za DataGridView
**                api_win.VW_MODERATORI_LISTA   → moderatori za DataGridView
**                api_win.VW_TURNIRI_PRIKAZ     → turniri za DataGridView
**                api_win.VW_MODERATORI_PRIKAZ  → moderatori za ComboBox
**
**              PROCEDURE — Prijava i registracija:
**                api_win.PRIJAVA_KORISNIKA     → provera kredencijala
**                api_win.CLAN_REGISTRACIJA     → self-service registracija
**
**              PROCEDURE — Upravljanje članovima:
**                api_win.CLAN_DODAJ_KOMPLETNO      → admin dodaje člana
**                api_win.CLAN_IZMENI_KOMPLETNO     → admin menja člana
**                api_win.CLAN_OBRISI               → admin briše člana
**                api_win.CLAN_PROVERI_AKTIVNOST    → provera da li ima aktivnosti
**                api_win.CLAN_VRATI_SPECIFIKACIJU  → spec. podatak po ulozi
**                api_win.IGRAC_VRATI_LISTU         → lista igrača
**                api_win.IGRAC_VRATI_PROFIL        → profil + učešća igrača
**                api_win.IGRAC_VRATI_STATISTIKU    → statistika igrača
**                api_win.MODERATOR_VRATI_LISTU     → lista moderatora
**                api_win.MODERATOR_VRATI_DETALJE   → detalji moderatora
**                api_win.ADMIN_VRATI_LISTU         → lista administratora
**                api_win.KORISNIK_VRATI_PO_CLANU   → nalog po Id člana
**
**              PROCEDURE — Upravljanje igrama:
**                api_win.IGRA_SACUVAJ   → unos nove igre
**                api_win.IGRA_IZMENI    → izmena igre
**                api_win.IGRA_OBRISI    → brisanje igre
**
**              PROCEDURE — Upravljanje turnirima:
**                api_win.TURNIR_ZAPOCNI             → kreiranje turnira
**                api_win.TURNIR_IZMENI_ZAPOCNI      → izmena turnira
**                api_win.TURNIR_OBRISI              → brisanje turnira
**                api_win.TURNIR_VRATI_DETALJE       → detalji turnira (2 result seta)
**                api_win.TURNIRI_VRATI_ZA_MODERATORA → turniri moderatora
**                api_win.TURNIR_DODAJ_PARTIJU        → unos partije
**                api_win.TURNIR_EVIDENTIRAJ_UCESCE   → evidentiranje učešća
**
**  DATUM:      15.03.2026.
**  AUTORI:     Tijana Milosavljević 2022/0009 i Strahinja Mitov 2022/0022
**  MENTORI:    Prof. dr Saša D. Lazarević i Kristina S. Jovanović
*/

USE [turnir];
GO

-- =====================================================
-- POGLEDI
-- Koriste spec poglede — api_win ne pristupa impl.
-- Svi imaju WITH ENCRYPTION (enkapsulacija).
-- Imenovanje: UPPER_CASE (NZ-11).
-- =====================================================

-- -----------------------------------------------
-- api_win.VW_IGRE
-- Igre za punjenje ComboBox-a u formama
-- DodajIgru i UpravljajIgrom.
-- Prikazuje Id, Naziv, Kategoriju i Tip igre.
-- Koristi spec.vw_IGRE (spec → api_win).
-- -----------------------------------------------
CREATE OR ALTER VIEW api_win.VW_IGRE
WITH ENCRYPTION
AS
    SELECT
        [Id]         = i.[Id],
        [Naziv]      = i.[Naziv],
        [Kategorija] = i.[Kategorija],
        [Tip]        = i.[Tip]
    FROM spec.vw_IGRE AS i;
GO

-- -----------------------------------------------
-- api_win.VW_SVE_IGRE_TABELA
-- Igre za prikaz u DataGridView forme PrikazIgara.
-- Kolona [Ekspanzija/Osnovna Igra] pokazuje da li
-- je igra ekspanzija ili osnovna — korisniku
-- razumljiv naziv umesto tehničke vrednosti Tip.
-- Koristi spec.vw_IGRE (spec → api_win).
-- -----------------------------------------------
CREATE OR ALTER VIEW api_win.VW_SVE_IGRE_TABELA
WITH ENCRYPTION
AS
    SELECT
        [Id]                      = i.[Id],
        [Naziv]                   = i.[Naziv],
        [Kategorija]              = i.[Kategorija],
        [Ekspanzija/Osnovna Igra] = i.[Tip]
    FROM spec.vw_IGRE AS i;
GO

-- -----------------------------------------------
-- api_win.VW_IGRACI_LISTA
-- Igrači za prikaz u DataGridView forme PrikazClanova.
-- Prikazuje samo osnovne podatke (Id, Ime, Prezime, Rang)
-- bez telefona i lozinke — princip minimalnog
-- izlaganja podataka (need-to-know).
-- Koristi spec.vw_IGRACI (spec → api_win).
-- -----------------------------------------------
CREATE OR ALTER VIEW api_win.VW_IGRACI_LISTA
WITH ENCRYPTION
AS
    SELECT
        [Id]      = g.[Id],
        [Ime]     = g.[Ime],
        [Prezime] = g.[Prezime],
        [Rang]    = g.[Rang]
    FROM spec.vw_IGRACI AS g;
GO

-- -----------------------------------------------
-- api_win.VW_MODERATORI_LISTA
-- Moderatori za prikaz u DataGridView forme PrikazClanova.
-- Koristi spec.vw_MODERATORI (spec → api_win).
-- -----------------------------------------------
CREATE OR ALTER VIEW api_win.VW_MODERATORI_LISTA
WITH ENCRYPTION
AS
    SELECT
        [Id]               = m.[Id],
        [Ime]              = m.[Ime],
        [Prezime]          = m.[Prezime],
        [Broj_sertifikata] = m.[BrojSertifikata]
    FROM spec.vw_MODERATORI AS m;
GO

-- -----------------------------------------------
-- api_win.VW_TURNIRI_PRIKAZ
-- Turniri za prikaz u DataGridView forme PrikazTurnira.
-- Sadrži sve podatke potrebne za prikaz: naziv igre
-- i ime moderatora umesto njihovih ID-jeva.
-- Koristi spec.vw_TURNIRI (spec → api_win).
-- -----------------------------------------------
CREATE OR ALTER VIEW api_win.VW_TURNIRI_PRIKAZ
WITH ENCRYPTION
AS
    SELECT
        [Id]               = t.[Id],
        [Naziv]            = t.[Naziv],
        [Nagradni_fond]    = t.[NagradniFond],
        [Datum_odrzavanja] = t.[DatumOdrzavanja],
        [IgraId]           = t.[IdIgre],
        [IgraNaziv]        = t.[NazivIgre],
        [ModId]            = t.[IdModeratora],
        [Ime]              = t.[ModeratorIme],
        [Prezime]          = t.[ModeratorPrezime],
        [Broj_sertifikata] = t.[BrojSertifikata]
    FROM spec.vw_TURNIRI AS t;
GO

-- -----------------------------------------------
-- api_win.VW_MODERATORI_PRIKAZ
-- Moderatori za punjenje ComboBox-a forme DodajTurnir.
-- Prikazuje puno ime i prezime kao jednu kolonu
-- radi jednostavnijeg prikaza u ComboBox-u.
-- Koristi spec.vw_MODERATORI (spec → api_win).
-- -----------------------------------------------
CREATE OR ALTER VIEW api_win.VW_MODERATORI_PRIKAZ
WITH ENCRYPTION
AS
    SELECT
        [Id]               = m.[Id],
        [Ime i prezime]    = m.[Ime] + N' ' + m.[Prezime],
        [Broj sertifikata] = m.[BrojSertifikata],
        [Korisnicko ime]   = m.[KorisnickoIme]
    FROM spec.vw_MODERATORI AS m;
GO

GRANT SELECT ON api_win.VW_IGRE              TO DataProviderWin;
GRANT SELECT ON api_win.VW_SVE_IGRE_TABELA   TO DataProviderWin;
GRANT SELECT ON api_win.VW_IGRACI_LISTA      TO DataProviderWin;
GRANT SELECT ON api_win.VW_MODERATORI_LISTA  TO DataProviderWin;
GRANT SELECT ON api_win.VW_TURNIRI_PRIKAZ    TO DataProviderWin;
GRANT SELECT ON api_win.VW_MODERATORI_PRIKAZ TO DataProviderWin;
GO

-- =====================================================
-- PROCEDURE — PRIJAVA I REGISTRACIJA
-- =====================================================

-- -----------------------------------------------
-- api_win.PRIJAVA_KORISNIKA
-- Forma: Prijava.cs — korisnik upisuje kredencijale.
-- Delegira spec.upr_ProveriKorisnika.
-- Vraća 1 red ako su kredencijali ispravni,
-- ili 0 redova ako nisu (forma prikazuje poruku).
-- -----------------------------------------------
CREATE OR ALTER PROCEDURE api_win.PRIJAVA_KORISNIKA(
    @Username NVARCHAR(50),
    @Password NVARCHAR(50))
WITH ENCRYPTION, EXECUTE AS 'Tijana'
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        EXEC spec.upr_ProveriKorisnika
            @KorisnickoIme = @Username,
            @Lozinka       = @Password;
    END TRY
    BEGIN CATCH
        DECLARE @ErrNum INT           = ERROR_NUMBER();
        DECLARE @ErrMsg NVARCHAR(400) = ERROR_MESSAGE();
        EXEC impl.uprLogError @ErrorNumber = @ErrNum, @ErrorMessage = @ErrMsg,
            @ProcedureName = N'api_win.PRIJAVA_KORISNIKA';
        THROW;
    END CATCH;
END;
GO

-- -----------------------------------------------
-- api_win.CLAN_REGISTRACIJA
-- Forma: Registracija.cs — korisnik se registruje
-- sam (self-service).
-- Delegira spec.upr_InsertClan.
-- -----------------------------------------------
CREATE OR ALTER PROCEDURE api_win.CLAN_REGISTRACIJA(
    @Ime               NVARCHAR(50),
    @Prezime           NVARCHAR(50),
    @BrojTelefona      NVARCHAR(50),
    @User              NVARCHAR(50),
    @Pass              NVARCHAR(50),
    @Uloga             NVARCHAR(20),
    @SpecificniPodatak NVARCHAR(100) = NULL)
WITH ENCRYPTION, EXECUTE AS 'Tijana'
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        DECLARE @NoviId INT;
        EXEC spec.upr_InsertClan
            @Ime               = @Ime,
            @Prezime           = @Prezime,
            @BrojTelefona      = @BrojTelefona,
            @KorisnickoIme     = @User,
            @Lozinka           = @Pass,
            @Uloga             = @Uloga,
            @SpecificniPodatak = @SpecificniPodatak,
            @NoviId            = @NoviId OUTPUT;
    END TRY
    BEGIN CATCH
        DECLARE @ErrNum INT           = ERROR_NUMBER();
        DECLARE @ErrMsg NVARCHAR(400) = ERROR_MESSAGE();
        EXEC impl.uprLogError @ErrorNumber = @ErrNum, @ErrorMessage = @ErrMsg,
            @ProcedureName = N'api_win.CLAN_REGISTRACIJA';
        THROW;
    END CATCH;
END;
GO

-- =====================================================
-- PROCEDURE — UPRAVLJANJE ČLANOVIMA
-- =====================================================

-- -----------------------------------------------
-- api_win.CLAN_DODAJ_KOMPLETNO
-- Forma: DodajClana.cs — admin dodaje novog člana
-- sa korisničkim nalogom i specijalizacijom.
-- Delegira spec.upr_InsertClan.
-- -----------------------------------------------
CREATE OR ALTER PROCEDURE api_win.CLAN_DODAJ_KOMPLETNO(
    @Ime     NVARCHAR(50),
    @Prezime NVARCHAR(50),
    @Telefon NVARCHAR(50),
    @Datum   DATETIME,
    @Uloga   NVARCHAR(20),
    @Spec    NVARCHAR(100) = NULL,
    @User    NVARCHAR(50)  = NULL,
    @Pass    NVARCHAR(50)  = NULL)
WITH ENCRYPTION, EXECUTE AS 'Tijana'
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        DECLARE @NoviId INT;
        EXEC spec.upr_InsertClan
            @Ime               = @Ime,
            @Prezime           = @Prezime,
            @BrojTelefona      = @Telefon,
            @KorisnickoIme     = @User,
            @Lozinka           = @Pass,
            @Uloga             = @Uloga,
            @SpecificniPodatak = @Spec,
            @NoviId            = @NoviId OUTPUT;
    END TRY
    BEGIN CATCH
        DECLARE @ErrNum INT           = ERROR_NUMBER();
        DECLARE @ErrMsg NVARCHAR(400) = ERROR_MESSAGE();
        EXEC impl.uprLogError @ErrorNumber = @ErrNum, @ErrorMessage = @ErrMsg,
            @ProcedureName = N'api_win.CLAN_DODAJ_KOMPLETNO';
        THROW;
    END CATCH;
END;
GO

-- -----------------------------------------------
-- api_win.CLAN_IZMENI_KOMPLETNO
-- Forma: UpravljajClanom.cs (btnSacuvaj) —
-- admin menja podatke člana, ulogu i spec. podatak.
-- Delegira spec.upr_UpdateClan.
-- -----------------------------------------------
CREATE OR ALTER PROCEDURE api_win.CLAN_IZMENI_KOMPLETNO(
    @IdClana       INT,
    @Ime           NVARCHAR(50),
    @Prezime       NVARCHAR(50),
    @Telefon       NVARCHAR(50),
    @Datum         DATETIME,
    @KorisnickoIme NVARCHAR(50),
    @Lozinka       NVARCHAR(50),
    @NovaUloga     NVARCHAR(20),
    @SpecPodatak   NVARCHAR(100) = NULL)
WITH ENCRYPTION, EXECUTE AS 'Tijana'
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        EXEC spec.upr_UpdateClan
            @IdClana           = @IdClana,
            @Ime               = @Ime,
            @Prezime           = @Prezime,
            @BrojTelefona      = @Telefon,
            @KorisnickoIme     = @KorisnickoIme,
            @Lozinka           = @Lozinka,
            @NovaUloga         = @NovaUloga,
            @SpecificniPodatak = @SpecPodatak;
    END TRY
    BEGIN CATCH
        DECLARE @ErrNum INT           = ERROR_NUMBER();
        DECLARE @ErrMsg NVARCHAR(400) = ERROR_MESSAGE();
        EXEC impl.uprLogError @ErrorNumber = @ErrNum, @ErrorMessage = @ErrMsg,
            @ProcedureName = N'api_win.CLAN_IZMENI_KOMPLETNO';
        THROW;
    END CATCH;
END;
GO

-- -----------------------------------------------
-- api_win.CLAN_OBRISI
-- Forma: UpravljajClanom.cs (btnPotvrdiBrisanje) —
-- admin briše člana; SPI restrict provera u spec.
-- Delegira spec.upr_DeleteClan.
-- -----------------------------------------------
CREATE OR ALTER PROCEDURE api_win.CLAN_OBRISI(@ClanId INT)
WITH ENCRYPTION, EXECUTE AS 'Tijana'
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        EXEC spec.upr_DeleteClan @IdClana = @ClanId;
    END TRY
    BEGIN CATCH
        DECLARE @ErrNum INT           = ERROR_NUMBER();
        DECLARE @ErrMsg NVARCHAR(400) = ERROR_MESSAGE();
        EXEC impl.uprLogError @ErrorNumber = @ErrNum, @ErrorMessage = @ErrMsg,
            @ProcedureName = N'api_win.CLAN_OBRISI';
        THROW;
    END CATCH;
END;
GO

-- -----------------------------------------------
-- api_win.CLAN_PROVERI_AKTIVNOST
-- Forma: UpravljajClanom.cs (Load) — provera da
-- li član ima aktivnosti pre nego što se dozvoli
-- promena uloge. Vraća ImaAktivnost BIT.
-- Ako je true → uloga se zaključava u formi.
-- Delegira spec.upr_ProveriAktivnost.
-- -----------------------------------------------
CREATE OR ALTER PROCEDURE api_win.CLAN_PROVERI_AKTIVNOST(
    @ClanId INT,
    @Uloga  NVARCHAR(20))
WITH ENCRYPTION, EXECUTE AS 'Tijana'
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        EXEC spec.upr_ProveriAktivnost
            @IdClana = @ClanId,
            @Uloga   = @Uloga;
    END TRY
    BEGIN CATCH
        DECLARE @ErrNum INT           = ERROR_NUMBER();
        DECLARE @ErrMsg NVARCHAR(400) = ERROR_MESSAGE();
        EXEC impl.uprLogError @ErrorNumber = @ErrNum, @ErrorMessage = @ErrMsg,
            @ProcedureName = N'api_win.CLAN_PROVERI_AKTIVNOST';
        THROW;
    END CATCH;
END;
GO

-- -----------------------------------------------
-- api_win.CLAN_VRATI_SPECIFIKACIJU
-- Forma: UpravljajClanom.cs (Load) — puni
-- specijalno polje u formi prema ulozi člana:
--   Igrac     → Rang + Poeni
--   Moderator → BrojSertifikata
--   Admin     → BrojUgovora
-- Delegira spec.upr_VratiSpecifikaciju.
-- -----------------------------------------------
CREATE OR ALTER PROCEDURE api_win.CLAN_VRATI_SPECIFIKACIJU(
    @ClanId INT,
    @Uloga  NVARCHAR(20))
WITH ENCRYPTION, EXECUTE AS 'Tijana'
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        EXEC spec.upr_VratiSpecifikaciju
            @IdClana = @ClanId,
            @Uloga   = @Uloga;
    END TRY
    BEGIN CATCH
        DECLARE @ErrNum INT           = ERROR_NUMBER();
        DECLARE @ErrMsg NVARCHAR(400) = ERROR_MESSAGE();
        EXEC impl.uprLogError @ErrorNumber = @ErrNum, @ErrorMessage = @ErrMsg,
            @ProcedureName = N'api_win.CLAN_VRATI_SPECIFIKACIJU';
        THROW;
    END CATCH;
END;
GO

-- -----------------------------------------------
-- api_win.IGRAC_VRATI_LISTU
-- Forma: PrikazClanova.cs — puni DataGridView
-- svim igračima sa detaljima (telefon, rang, poeni).
-- Delegira spec.upr_VratiIgrace.
-- -----------------------------------------------
CREATE OR ALTER PROCEDURE api_win.IGRAC_VRATI_LISTU
WITH ENCRYPTION, EXECUTE AS 'Tijana'
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        EXEC spec.upr_VratiIgrace;
    END TRY
    BEGIN CATCH
        DECLARE @ErrNum INT           = ERROR_NUMBER();
        DECLARE @ErrMsg NVARCHAR(400) = ERROR_MESSAGE();
        EXEC impl.uprLogError @ErrorNumber = @ErrNum, @ErrorMessage = @ErrMsg,
            @ProcedureName = N'api_win.IGRAC_VRATI_LISTU';
        THROW;
    END CATCH;
END;
GO

-- -----------------------------------------------
-- api_win.IGRAC_VRATI_PROFIL
-- Forma: PrikazUcescaIgraca.cs — učitava profil
-- i listu učešća igrača po prijavi.
-- Vraća 2 result seta: (1) profil, (2) učešća.
-- Delegira spec.upr_VratiProfilIgraca.
-- -----------------------------------------------
CREATE OR ALTER PROCEDURE api_win.IGRAC_VRATI_PROFIL(@IdIgraca INT)
WITH ENCRYPTION, EXECUTE AS 'Tijana'
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        EXEC spec.upr_VratiProfilIgraca @IdIgraca = @IdIgraca;
    END TRY
    BEGIN CATCH
        DECLARE @ErrNum INT           = ERROR_NUMBER();
        DECLARE @ErrMsg NVARCHAR(400) = ERROR_MESSAGE();
        EXEC impl.uprLogError @ErrorNumber = @ErrNum, @ErrorMessage = @ErrMsg,
            @ProcedureName = N'api_win.IGRAC_VRATI_PROFIL';
        THROW;
    END CATCH;
END;
GO

-- -----------------------------------------------
-- api_win.IGRAC_VRATI_STATISTIKU
-- Forma: StatistikaIgraca.cs — prikazuje 4 broja:
-- BrojTurnira, UkupnoPoena, BrojPobeda, Procenat.
-- Boja Procenat zavisi od vrednosti:
--   > 50% → zelena, > 0% → narandžasta, 0% → siva.
-- Delegira spec.upr_VratiStatistikuIgraca.
-- -----------------------------------------------
CREATE OR ALTER PROCEDURE api_win.IGRAC_VRATI_STATISTIKU(@IdIgraca INT)
WITH ENCRYPTION, EXECUTE AS 'Tijana'
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        EXEC spec.upr_VratiStatistikuIgraca @IdIgraca = @IdIgraca;
    END TRY
    BEGIN CATCH
        DECLARE @ErrNum INT           = ERROR_NUMBER();
        DECLARE @ErrMsg NVARCHAR(400) = ERROR_MESSAGE();
        EXEC impl.uprLogError @ErrorNumber = @ErrNum, @ErrorMessage = @ErrMsg,
            @ProcedureName = N'api_win.IGRAC_VRATI_STATISTIKU';
        THROW;
    END CATCH;
END;
GO

-- -----------------------------------------------
-- api_win.MODERATOR_VRATI_LISTU
-- Forma: PrikazClanova.cs — puni DataGridView
-- svim moderatorima sa detaljima.
-- Delegira spec.upr_VratiModeratoreListu.
-- -----------------------------------------------
CREATE OR ALTER PROCEDURE api_win.MODERATOR_VRATI_LISTU
WITH ENCRYPTION, EXECUTE AS 'Tijana'
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        EXEC spec.upr_VratiModeratoreListu;
    END TRY
    BEGIN CATCH
        DECLARE @ErrNum INT           = ERROR_NUMBER();
        DECLARE @ErrMsg NVARCHAR(400) = ERROR_MESSAGE();
        EXEC impl.uprLogError @ErrorNumber = @ErrNum, @ErrorMessage = @ErrMsg,
            @ProcedureName = N'api_win.MODERATOR_VRATI_LISTU';
        THROW;
    END CATCH;
END;
GO

-- -----------------------------------------------
-- api_win.MODERATOR_VRATI_DETALJE
-- Forma: PrikazUcescaModeratora.cs — učitava
-- detalje moderatora po prijavi.
-- Delegira spec.upr_VratiDetaljeModeratora.
-- -----------------------------------------------
CREATE OR ALTER PROCEDURE api_win.MODERATOR_VRATI_DETALJE(@Id INT)
WITH ENCRYPTION, EXECUTE AS 'Tijana'
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        EXEC spec.upr_VratiDetaljeModeratora @IdModera = @Id;
    END TRY
    BEGIN CATCH
        DECLARE @ErrNum INT           = ERROR_NUMBER();
        DECLARE @ErrMsg NVARCHAR(400) = ERROR_MESSAGE();
        EXEC impl.uprLogError @ErrorNumber = @ErrNum, @ErrorMessage = @ErrMsg,
            @ProcedureName = N'api_win.MODERATOR_VRATI_DETALJE';
        THROW;
    END CATCH;
END;
GO

-- -----------------------------------------------
-- api_win.ADMIN_VRATI_LISTU
-- Forma: PrikazClanova.cs — puni DataGridView
-- svim administratorima sa detaljima.
-- Delegira spec.upr_VratiAdmineListu.
-- -----------------------------------------------
CREATE OR ALTER PROCEDURE api_win.ADMIN_VRATI_LISTU
WITH ENCRYPTION, EXECUTE AS 'Tijana'
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        EXEC spec.upr_VratiAdmineListu;
    END TRY
    BEGIN CATCH
        DECLARE @ErrNum INT           = ERROR_NUMBER();
        DECLARE @ErrMsg NVARCHAR(400) = ERROR_MESSAGE();
        EXEC impl.uprLogError @ErrorNumber = @ErrNum, @ErrorMessage = @ErrMsg,
            @ProcedureName = N'api_win.ADMIN_VRATI_LISTU';
        THROW;
    END CATCH;
END;
GO

-- -----------------------------------------------
-- api_win.KORISNIK_VRATI_PO_CLANU
-- Forma: PrikazClanova.cs (klik Upravljaj) —
-- učitava korisnički nalog za izabranog člana
-- kako bi forma UpravljajClanom bila prepopunjena.
-- Delegira spec.upr_VratiKorisnikaPoClanu.
-- -----------------------------------------------
CREATE OR ALTER PROCEDURE api_win.KORISNIK_VRATI_PO_CLANU(@ClanId INT)
WITH ENCRYPTION, EXECUTE AS 'Tijana'
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        EXEC spec.upr_VratiKorisnikaPoClanu @IdClana = @ClanId;
    END TRY
    BEGIN CATCH
        DECLARE @ErrNum INT           = ERROR_NUMBER();
        DECLARE @ErrMsg NVARCHAR(400) = ERROR_MESSAGE();
        EXEC impl.uprLogError @ErrorNumber = @ErrNum, @ErrorMessage = @ErrMsg,
            @ProcedureName = N'api_win.KORISNIK_VRATI_PO_CLANU';
        THROW;
    END CATCH;
END;
GO

-- =====================================================
-- PROCEDURE — UPRAVLJANJE IGRAMA
-- =====================================================

-- -----------------------------------------------
-- api_win.IGRA_SACUVAJ
-- Forma: DodajIgru.cs (btnSacuvaj) — korisnik
-- unosi naziv, kategoriju i opciono osnovnu igru
-- (checkEkspanzija određuje da li je ekspanzija).
-- Delegira spec.upr_InsertIgra.
-- -----------------------------------------------
CREATE OR ALTER PROCEDURE api_win.IGRA_SACUVAJ(
    @Naziv      NVARCHAR(50),
    @Kategorija NVARCHAR(50),
    @IdOsnovne  INT = NULL)
WITH ENCRYPTION, EXECUTE AS 'Tijana'
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        DECLARE @NoviId INT;
        EXEC spec.upr_InsertIgra
            @Naziv      = @Naziv,
            @Kategorija = @Kategorija,
            @IdOsnovne  = @IdOsnovne,
            @NoviId     = @NoviId OUTPUT;
    END TRY
    BEGIN CATCH
        DECLARE @ErrNum INT           = ERROR_NUMBER();
        DECLARE @ErrMsg NVARCHAR(400) = ERROR_MESSAGE();
        EXEC impl.uprLogError @ErrorNumber = @ErrNum, @ErrorMessage = @ErrMsg,
            @ProcedureName = N'api_win.IGRA_SACUVAJ';
        THROW;
    END CATCH;
END;
GO

-- -----------------------------------------------
-- api_win.IGRA_IZMENI
-- Forma: UpravljajIgrom.cs (btnZelimDaPromenim
-- → korisnik menja podatke → btnPotvrdi).
-- Delegira spec.upr_UpdateIgra.
-- -----------------------------------------------
CREATE OR ALTER PROCEDURE api_win.IGRA_IZMENI(
    @Id         INT,
    @Naziv      NVARCHAR(50),
    @Kategorija NVARCHAR(50),
    @IdOsnovne  INT = NULL)
WITH ENCRYPTION, EXECUTE AS 'Tijana'
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        EXEC spec.upr_UpdateIgra
            @Id         = @Id,
            @Naziv      = @Naziv,
            @Kategorija = @Kategorija,
            @IdOsnovne  = @IdOsnovne;
    END TRY
    BEGIN CATCH
        DECLARE @ErrNum INT           = ERROR_NUMBER();
        DECLARE @ErrMsg NVARCHAR(400) = ERROR_MESSAGE();
        EXEC impl.uprLogError @ErrorNumber = @ErrNum, @ErrorMessage = @ErrMsg,
            @ProcedureName = N'api_win.IGRA_IZMENI';
        THROW;
    END CATCH;
END;
GO

-- -----------------------------------------------
-- api_win.IGRA_OBRISI
-- Forma: UpravljajIgrom.cs (btnZelimDaObrisem
-- → korisnik potvrdi → btnPotvrdi).
-- SPI restrict: ne može da se obriše ako ima
-- ekspanzije ili ako je korišćena u turnirima.
-- Delegira spec.upr_DeleteIgra.
-- -----------------------------------------------
CREATE OR ALTER PROCEDURE api_win.IGRA_OBRISI(@Id INT)
WITH ENCRYPTION, EXECUTE AS 'Tijana'
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        EXEC spec.upr_DeleteIgra @Id = @Id;
    END TRY
    BEGIN CATCH
        DECLARE @ErrNum INT           = ERROR_NUMBER();
        DECLARE @ErrMsg NVARCHAR(400) = ERROR_MESSAGE();
        EXEC impl.uprLogError @ErrorNumber = @ErrNum, @ErrorMessage = @ErrMsg,
            @ProcedureName = N'api_win.IGRA_OBRISI';
        THROW;
    END CATCH;
END;
GO

-- =====================================================
-- PROCEDURE — UPRAVLJANJE TURNIRIMA
-- =====================================================

-- -----------------------------------------------
-- api_win.TURNIR_ZAPOCNI
-- Forma: DodajTurnir.cs (korak 1 od 3) —
-- kreira novi turnir i vraća @NoviId.
-- Aplikacija koristi @NoviId za dodavanje partija
-- i evidentiranje učešća u narednim koracima.
-- Delegira spec.upr_InsertTurnir.
-- -----------------------------------------------
CREATE OR ALTER PROCEDURE api_win.TURNIR_ZAPOCNI(
    @Naziv        NVARCHAR(100),
    @NagradniFond DECIMAL(10,2),
    @Datum        DATETIME,
    @IdIgre       INT,
    @IdModeratora INT,
    @NoviId       INT OUTPUT)
WITH ENCRYPTION, EXECUTE AS 'Tijana'
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        EXEC spec.upr_InsertTurnir
            @Naziv        = @Naziv,
            @NagradniFond = @NagradniFond,
            @Datum        = @Datum,
            @IdIgre       = @IdIgre,
            @IdModeratora = @IdModeratora,
            @NoviId       = @NoviId OUTPUT;
    END TRY
    BEGIN CATCH
        DECLARE @ErrNum INT           = ERROR_NUMBER();
        DECLARE @ErrMsg NVARCHAR(400) = ERROR_MESSAGE();
        EXEC impl.uprLogError @ErrorNumber = @ErrNum, @ErrorMessage = @ErrMsg,
            @ProcedureName = N'api_win.TURNIR_ZAPOCNI';
        THROW;
    END CATCH;
END;
GO

-- -----------------------------------------------
-- api_win.TURNIR_IZMENI_ZAPOCNI
-- Forma: UpravljajTurnirom.cs (btnSacuvajPromene,
-- korak 1 od 3) — menja podatke turnira i briše
-- stare partije/učešća (resetovanje rezultata).
-- Nakon ovoga aplikacija dodaje nove partije
-- i evidentira novo učešće.
-- Delegira spec.upr_UpdateTurnir.
-- -----------------------------------------------
CREATE OR ALTER PROCEDURE api_win.TURNIR_IZMENI_ZAPOCNI(
    @Id           INT,
    @Naziv        NVARCHAR(100),
    @NagradniFond DECIMAL(10,2),
    @Datum        DATETIME,
    @IdIgre       INT,
    @IdMod        INT)
WITH ENCRYPTION, EXECUTE AS 'Tijana'
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        EXEC spec.upr_UpdateTurnir
            @Id           = @Id,
            @Naziv        = @Naziv,
            @NagradniFond = @NagradniFond,
            @Datum        = @Datum,
            @IdIgre       = @IdIgre,
            @IdModeratora = @IdMod;
    END TRY
    BEGIN CATCH
        DECLARE @ErrNum INT           = ERROR_NUMBER();
        DECLARE @ErrMsg NVARCHAR(400) = ERROR_MESSAGE();
        EXEC impl.uprLogError @ErrorNumber = @ErrNum, @ErrorMessage = @ErrMsg,
            @ProcedureName = N'api_win.TURNIR_IZMENI_ZAPOCNI';
        THROW;
    END CATCH;
END;
GO

-- -----------------------------------------------
-- api_win.TURNIR_OBRISI
-- Forma: UpravljajTurnirom.cs (btnPotvrdiBrisanje)
-- — samo Admin vidi ovo dugme.
-- Kaskadno briše partije i učešća, pa turnir.
-- Delegira spec.upr_DeleteTurnir.
-- -----------------------------------------------
CREATE OR ALTER PROCEDURE api_win.TURNIR_OBRISI(@Id INT)
WITH ENCRYPTION, EXECUTE AS 'Tijana'
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        EXEC spec.upr_DeleteTurnir @Id = @Id;
    END TRY
    BEGIN CATCH
        DECLARE @ErrNum INT           = ERROR_NUMBER();
        DECLARE @ErrMsg NVARCHAR(400) = ERROR_MESSAGE();
        EXEC impl.uprLogError @ErrorNumber = @ErrNum, @ErrorMessage = @ErrMsg,
            @ProcedureName = N'api_win.TURNIR_OBRISI';
        THROW;
    END CATCH;
END;
GO

-- -----------------------------------------------
-- api_win.TURNIR_VRATI_DETALJE
-- Forma: UpravljajTurnirom.cs (Load) — učitava
-- kompletan prikaz turnira.
-- Vraća 2 result seta:
--   (1) Podaci o turniru (naziv, fond, igra, mod.)
--   (2) Lista partija sa imenima igrača i poenima
-- Delegira spec.upr_VratiDetaljeTurnira.
-- -----------------------------------------------
CREATE OR ALTER PROCEDURE api_win.TURNIR_VRATI_DETALJE(@IdTurnira INT)
WITH ENCRYPTION, EXECUTE AS 'Tijana'
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        EXEC spec.upr_VratiDetaljeTurnira @IdTurnira = @IdTurnira;
    END TRY
    BEGIN CATCH
        DECLARE @ErrNum INT           = ERROR_NUMBER();
        DECLARE @ErrMsg NVARCHAR(400) = ERROR_MESSAGE();
        EXEC impl.uprLogError @ErrorNumber = @ErrNum, @ErrorMessage = @ErrMsg,
            @ProcedureName = N'api_win.TURNIR_VRATI_DETALJE';
        THROW;
    END CATCH;
END;
GO

-- -----------------------------------------------
-- api_win.TURNIRI_VRATI_ZA_MODERATORA
-- Forma: PrikazUcescaModeratora.cs — prikazuje
-- sve turnire koje vodi prijavljeni moderator.
-- Delegira spec.upr_VratiTurnireZaModeratora.
-- -----------------------------------------------
CREATE OR ALTER PROCEDURE api_win.TURNIRI_VRATI_ZA_MODERATORA(@ModId INT)
WITH ENCRYPTION, EXECUTE AS 'Tijana'
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        EXEC spec.upr_VratiTurnireZaModeratora @IdModera = @ModId;
    END TRY
    BEGIN CATCH
        DECLARE @ErrNum INT           = ERROR_NUMBER();
        DECLARE @ErrMsg NVARCHAR(400) = ERROR_MESSAGE();
        EXEC impl.uprLogError @ErrorNumber = @ErrNum, @ErrorMessage = @ErrMsg,
            @ProcedureName = N'api_win.TURNIRI_VRATI_ZA_MODERATORA';
        THROW;
    END CATCH;
END;
GO

-- -----------------------------------------------
-- api_win.TURNIR_DODAJ_PARTIJU
-- Forma: DodajTurnir.cs / UpravljajTurnirom.cs
-- Dodaje jednu partiju na turnir.
-- Automatski ažurira učešće igrača (Recalculate).
-- Poziva se jednom po partiji, u petlji iz aplikacije.
-- Delegira spec.upr_InsertPartija.
-- -----------------------------------------------
CREATE OR ALTER PROCEDURE api_win.TURNIR_DODAJ_PARTIJU(
    @IdTurnira INT,
    @RedniBroj INT,
    @Trajanje  DECIMAL(10,2),
    @IdIgraca1 INT,
    @IdIgraca2 INT,
    @Poeni1    DECIMAL(10,2),
    @Poeni2    DECIMAL(10,2))
WITH ENCRYPTION, EXECUTE AS 'Tijana'
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        EXEC spec.upr_InsertPartija
            @IdTurnira = @IdTurnira,
            @RedniBroj = @RedniBroj,
            @Trajanje  = @Trajanje,
            @IdIgraca1 = @IdIgraca1,
            @IdIgraca2 = @IdIgraca2,
            @Poeni1    = @Poeni1,
            @Poeni2    = @Poeni2;
    END TRY
    BEGIN CATCH
        DECLARE @ErrNum INT           = ERROR_NUMBER();
        DECLARE @ErrMsg NVARCHAR(400) = ERROR_MESSAGE();
        EXEC impl.uprLogError @ErrorNumber = @ErrNum, @ErrorMessage = @ErrMsg,
            @ProcedureName = N'api_win.TURNIR_DODAJ_PARTIJU';
        THROW;
    END CATCH;
END;
GO

-- -----------------------------------------------
-- api_win.TURNIR_EVIDENTIRAJ_UCESCE
-- Forma: DodajTurnir.cs / UpravljajTurnirom.cs
-- Finalizuje učešće dva igrača:
-- upisuje ili ažurira ukupne poene i plasman
-- (Pobednik/Gubitnik) u tabeli tblUcesce.
-- Delegira spec.upr_EvidentirajUcesce.
-- -----------------------------------------------
CREATE OR ALTER PROCEDURE api_win.TURNIR_EVIDENTIRAJ_UCESCE(
    @IdTurnira INT,
    @IdIgraca1 INT,
    @Ukupno1   DECIMAL(18,2),
    @IdIgraca2 INT,
    @Ukupno2   DECIMAL(18,2))
WITH ENCRYPTION, EXECUTE AS 'Tijana'
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        EXEC spec.upr_EvidentirajUcesce
            @IdTurnira = @IdTurnira,
            @IdIgraca1 = @IdIgraca1,
            @Ukupno1   = @Ukupno1,
            @IdIgraca2 = @IdIgraca2,
            @Ukupno2   = @Ukupno2;
    END TRY
    BEGIN CATCH
        DECLARE @ErrNum INT           = ERROR_NUMBER();
        DECLARE @ErrMsg NVARCHAR(400) = ERROR_MESSAGE();
        EXEC impl.uprLogError @ErrorNumber = @ErrNum, @ErrorMessage = @ErrMsg,
            @ProcedureName = N'api_win.TURNIR_EVIDENTIRAJ_UCESCE';
        THROW;
    END CATCH;
END;
GO

GRANT EXECUTE ON SCHEMA::api_win TO DataProviderWin;
GO

PRINT '------------------------------------------------------------------';
PRINT N'  api_win sloj je kreiran - ' + FORMAT(GETDATE(), '', 'sr-latn-RS');
PRINT '------------------------------------------------------------------';
GO
