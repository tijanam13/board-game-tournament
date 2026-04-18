/*
**  PROJEKAT:   PRP - Programiranje repozitorijuma podataka
**              PRIMER: Turnir
**  DATOTEKA:   05_impl_Pogledi.sql
**  OPIS:       Kreiranje baznih pogleda u šemi impl.
**              impl pogledi su PRIVATNI — koriste ih isključivo
**              objekti u spec sloju. Aplikacija im ne pristupa
**              direktno (nije izložena kroz api_win).
**              Sadrže fizičke kolone (uključujući strane ključeve)
**              i spajaju tabele radi lakšeg korišćenja u spec sloju.
**
**              impl.vwClan          → svi članovi sa korisničkim nalogom
**              impl.vwIgrac         → igrači sa rangom, poenima i nalogom
**              impl.vwModerator     → moderatori sa sertifikatom i nalogom
**              impl.vwAdministrator → administratori sa ugovorom i nalogom
**              impl.vwTurnir        → turniri sa imenom igre i moderatora
**              impl.vwIgra          → igre sa tipom (osnovna/ekspanzija)
**
**  DATUM:      15.03.2026.
**  AUTORI:     Tijana Milosavljević 2022/0009 i Strahinja Mitov 2022/0022
**  MENTORI:    Prof. dr Saša D. Lazarević i Kristina S. Jovanović
*/

USE [turnir];
GO

-- ===================================================
-- 1. impl.vwClan
--    Privatni pogled koji spaja tblClan i tblKorisnik.
--    LEFT JOIN — prikazuje i članove bez korisničkog
--    naloga (Korisnicko_ime i Uloga su NULL u tom
--    slučaju). Koriste ga spec procedure za proveru
--    postojanja člana i učitavanje naloga.
-- ===================================================
CREATE OR ALTER VIEW impl.vwClan
AS
    SELECT
        c.Id,
        c.Ime,
        c.Prezime,
        c.Broj_telefona,
        c.Datum_uclanjenja,
        k.Korisnicko_ime,
        k.Uloga           
    FROM impl.tblClan      AS c
    LEFT JOIN impl.tblKorisnik AS k ON k.Id_clana = c.Id;
GO

SELECT Id, Ime, Prezime, Uloga FROM impl.vwClan;
GO

-- ===================================================
-- 2. impl.vwIgrac
--    Privatni pogled koji spaja tblClan, tblIgrac
--    i tblKorisnik za sve igrače.
--    INNER JOIN — prikazuje samo članove koji su
--    registrovani kao igrači (postoji red u tblIgrac).
--    Sadrži izvedene vrednosti: Rang i Ostvareni_poeni
--    koje ažurira triger trgAzurirajPoeneIRang.
-- ===================================================
CREATE OR ALTER VIEW impl.vwIgrac
AS
    SELECT
        c.Id,
        c.Ime,
        c.Prezime,
        i.Rang,            
        i.Ostvareni_poeni,  
        k.Korisnicko_ime
    FROM impl.tblClan      AS c
    INNER JOIN impl.tblIgrac    AS i ON i.Id_clana = c.Id
    INNER JOIN impl.tblKorisnik AS k ON k.Id_clana = c.Id;
GO

SELECT * FROM impl.vwIgrac;
GO

-- ===================================================
-- 3. impl.vwModerator
--    Privatni pogled koji spaja tblClan, tblModerator
--    i tblKorisnik za sve moderatore.
--    INNER JOIN — prikazuje samo članove koji su
--    registrovani kao moderatori (postoji red u
--    tblModerator). Koriste ga spec procedure za
--    proveru postojanja moderatora pri kreiranju
--    turnira.
-- ===================================================
CREATE OR ALTER VIEW impl.vwModerator
AS
    SELECT
        c.Id,
        c.Ime,
        c.Prezime,
        m.Broj_sertifikata,
        k.Korisnicko_ime
    FROM impl.tblClan          AS c
    INNER JOIN impl.tblModerator   AS m ON m.Id_clana = c.Id
    INNER JOIN impl.tblKorisnik    AS k ON k.Id_clana = c.Id;
GO

SELECT * FROM impl.vwModerator;
GO

-- ===================================================
-- 4. impl.vwAdministrator
--    Privatni pogled koji spaja tblClan,
--    tblAdministrator i tblKorisnik za sve admine.
--    INNER JOIN — prikazuje samo članove koji su
--    registrovani kao administratori.
-- ===================================================
CREATE OR ALTER VIEW impl.vwAdministrator
AS
    SELECT
        c.Id,
        c.Ime,
        c.Prezime,
        a.Broj_ugovora,
        k.Korisnicko_ime
    FROM impl.tblClan                AS c
    INNER JOIN impl.tblAdministrator AS a ON a.Id_clana = c.Id
    INNER JOIN impl.tblKorisnik      AS k ON k.Id_clana = c.Id;
GO

SELECT * FROM impl.vwAdministrator;
GO

-- ===================================================
-- 5. impl.vwTurnir
--    Privatni pogled koji spaja tblTurnir sa igrom
--    i moderatorom — zamenjuje ID-jeve čitljivim
--    imenima. Koriste ga spec pogledi (spec.vw_TURNIRI)
--    i procedure za prikaz detalja turnira.
--    Sadrži i fizičke kolone (Id_igre, Id_moderatora)
--    jer su potrebne spec sloju za provere.
-- ===================================================
CREATE OR ALTER VIEW impl.vwTurnir
AS
    SELECT
        t.Id,
        t.Naziv,
        t.Nagradni_fond,
        t.Datum_odrzavanja,
        t.Id_igre,                              
        i.Naziv               AS NazivIgre,
        t.Id_moderatora,                       
        c.Ime                 AS ImeModeratoraIme,
        c.Prezime             AS ImeModeratoraPrezime,
        m.Broj_sertifikata
    FROM impl.tblTurnir      AS t
    INNER JOIN impl.tblIgra      AS i ON i.Id       = t.Id_igre
    INNER JOIN impl.tblModerator AS m ON m.Id_clana = t.Id_moderatora
    INNER JOIN impl.tblClan      AS c ON c.Id       = t.Id_moderatora;
GO

SELECT * FROM impl.vwTurnir;
GO

-- ===================================================
-- 6. impl.vwIgra
--    Privatni pogled koji prikazuje igre sa tipom.
--    Samoreferencijalni LEFT JOIN na tblIgra:
--      i1 → igra koja se prikazuje
--      i2 → njena osnovna igra (NULL ako je osnovna)
--    TipIgre: naziv osnovne igre ako je ekspanzija,
--             ili 'Osnovna igra' ako nema osnovne.
--    Koristi ga spec.vw_IGRE.
-- ===================================================
CREATE OR ALTER VIEW impl.vwIgra
AS
    SELECT
        i1.Id,
        i1.Naziv,
        i1.Kategorija,
        i1.Id_osnovne_igre,                         
        ISNULL(i2.Naziv, N'Osnovna igra') AS TipIgre 
    FROM impl.tblIgra AS i1
    LEFT JOIN impl.tblIgra AS i2 ON i2.Id = i1.Id_osnovne_igre;
GO

SELECT * FROM impl.vwIgra;
GO

PRINT '------------------------------------------------------------------';
PRINT N'  impl pogledi su kreirani - ' + FORMAT(GETDATE(), '', 'sr-latn-RS');
PRINT '------------------------------------------------------------------';
GO
