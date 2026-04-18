/*
** PROJEKAT:   PRP - Programiranje repozitorijuma podataka
** PRIMER:     Turnir
** DATOTEKA:   07_spec_Pogledi.sql
** OPIS:       Kreiranje javnih pogleda u šemi spec.
**             Spec pogledi su javni deo DB ADT —
**             koriste ih api_win pogledi.
**             Svi pogledi imaju WITH ENCRYPTION.
**
** spec.vw_IGRACI             → igrači (osnovni)
** spec.vw_MODERATORI         → moderatori (osnovni)
** spec.vw_TURNIRI            → turniri
** spec.vw_IGRE               → igre
** spec.vw_IGRACI_DETALJI     → igrači sa telefonom i kor. imenom
** spec.vw_MODERATORI_DETALJI → moderatori sa telefonom i kor. imenom
** spec.vw_ADMINI_DETALJI     → administratori sa telefonom i kor. imenom
** spec.vw_KORISNIK           → korisnici sa podacima o članu
** spec.vw_UCESCE_IGRACA      → učešća igrača na turnirima
** spec.vw_TURNIRI_ZA_MOD     → turniri po moderatoru
** spec.vw_PARTIJE            → partije sa imenima igrača
**
** DATUM:      15.03.2026.
** AUTORI:     Tijana Milosavljević 2022/0009 i Strahinja Mitov 2022/0022
** MENTORI:    Prof. dr Saša D. Lazarević i Kristina S. Jovanović
*/

USE [turnir];
GO

-- =====================================================
-- 1. spec.vw_IGRACI
--    Osnovni javni prikaz igrača sa rangom i poenima.
-- =====================================================
CREATE OR ALTER VIEW spec.vw_IGRACI
WITH ENCRYPTION
AS
    SELECT
        [Id]            = i.Id,
        [Ime]           = i.Ime,
        [Prezime]       = i.Prezime,
        [Rang]          = i.Rang,
        [Poeni]         = i.Ostvareni_poeni,
        [KorisnickoIme] = i.Korisnicko_ime
    FROM impl.vwIgrac AS i;
GO

SELECT * FROM spec.vw_IGRACI;
GO

-- =====================================================
-- 2. spec.vw_MODERATORI
--    Osnovni javni prikaz moderatora sa sertifikatom.
-- =====================================================
CREATE OR ALTER VIEW spec.vw_MODERATORI
WITH ENCRYPTION
AS
    SELECT
        [Id]              = m.Id,
        [Ime]             = m.Ime,
        [Prezime]         = m.Prezime,
        [BrojSertifikata] = m.Broj_sertifikata,
        [KorisnickoIme]   = m.Korisnicko_ime
    FROM impl.vwModerator AS m;
GO

SELECT * FROM spec.vw_MODERATORI;
GO

-- =====================================================
-- 3. spec.vw_TURNIRI
--    Javni prikaz svih turnira sa podacima o igri i moderatoru.
-- =====================================================
CREATE OR ALTER VIEW spec.vw_TURNIRI
WITH ENCRYPTION
AS
    SELECT
        [Id]              = t.Id,
        [Naziv]           = t.Naziv,
        [NagradniFond]    = t.Nagradni_fond,
        [DatumOdrzavanja] = t.Datum_odrzavanja,
        [NazivIgre]       = t.NazivIgre,
        [IdIgre]          = t.Id_igre,
        [IdModeratora]    = t.Id_moderatora,
        [Moderator]       = t.ImeModeratoraIme + N' ' + t.ImeModeratoraPrezime,
        [ModeratorIme]    = t.ImeModeratoraIme,
        [ModeratorPrezime]= t.ImeModeratoraPrezime,
        [BrojSertifikata] = t.Broj_sertifikata
    FROM impl.vwTurnir AS t;
GO

SELECT * FROM spec.vw_TURNIRI;
GO

-- =====================================================
-- 4. spec.vw_IGRE
--    Katalog igara sa kategorijom i tipom (osnovna/ekspanzija).
-- =====================================================
CREATE OR ALTER VIEW spec.vw_IGRE
WITH ENCRYPTION
AS
    SELECT
        [Id]         = i.Id,
        [Naziv]      = i.Naziv,
        [Kategorija] = i.Kategorija,
        [Tip]        = i.TipIgre
    FROM impl.vwIgra AS i;
GO

SELECT * FROM spec.vw_IGRE;
GO

-- =====================================================
-- 5. spec.vw_IGRACI_DETALJI
--    Igrači sa detaljnim kontakt podacima i nalogom.
-- =====================================================
CREATE OR ALTER VIEW spec.vw_IGRACI_DETALJI
WITH ENCRYPTION
AS
    SELECT
        [Id]            = c.Id,
        [Ime]           = c.Ime,
        [Prezime]       = c.Prezime,
        [BrojTelefona]  = c.Broj_telefona,
        [Rang]          = i.Rang,
        [Poeni]         = i.Ostvareni_poeni,
        [KorisnickoIme] = ISNULL(k.Korisnicko_ime, N'NA')
    FROM impl.tblClan      AS c
    INNER JOIN impl.tblIgrac    AS i ON i.Id_clana = c.Id
    LEFT  JOIN impl.tblKorisnik AS k ON k.Id_clana = c.Id;
GO

-- =====================================================
-- 6. spec.vw_MODERATORI_DETALJI
--    Moderatori sa telefonom i korisničkim imenom.
-- =====================================================
CREATE OR ALTER VIEW spec.vw_MODERATORI_DETALJI
WITH ENCRYPTION
AS
    SELECT
        [Id]              = c.Id,
        [Ime]             = c.Ime,
        [Prezime]         = c.Prezime,
        [BrojTelefona]    = c.Broj_telefona,
        [BrojSertifikata] = m.Broj_sertifikata,
        [KorisnickoIme]   = ISNULL(k.Korisnicko_ime, N'NA')
    FROM impl.tblClan          AS c
    INNER JOIN impl.tblModerator   AS m ON m.Id_clana = c.Id
    LEFT  JOIN impl.tblKorisnik    AS k ON k.Id_clana = c.Id;
GO

-- =====================================================
-- 7. spec.vw_ADMINI_DETALJI
--    Administratori sa telefonom i korisničkim imenom.
-- =====================================================
CREATE OR ALTER VIEW spec.vw_ADMINI_DETALJI
WITH ENCRYPTION
AS
    SELECT
        [Id]            = c.Id,
        [Ime]           = c.Ime,
        [Prezime]       = c.Prezime,
        [BrojTelefona]  = c.Broj_telefona,
        [BrojUgovora]   = a.Broj_ugovora,
        [KorisnickoIme] = ISNULL(k.Korisnicko_ime, N'NA')
    FROM impl.tblClan               AS c
    INNER JOIN impl.tblAdministrator   AS a ON a.Id_clana = c.Id
    LEFT  JOIN impl.tblKorisnik        AS k ON k.Id_clana = c.Id;
GO

-- =====================================================
-- 8. spec.vw_KORISNIK
--    Korisnici sa podacima o članu (koristi se za autentikaciju).
-- =====================================================
CREATE OR ALTER VIEW spec.vw_KORISNIK
WITH ENCRYPTION
AS
    SELECT
        [IdClana]         = k.Id_clana,
        [KorisnickoIme]   = k.Korisnicko_ime,
        [Lozinka]         = k.Lozinka,
        [Uloga]           = k.Uloga,
        [Ime]             = c.Ime,
        [Prezime]         = c.Prezime,
        [BrojTelefona]    = c.Broj_telefona,
        [DatumUclanjenja] = c.Datum_uclanjenja
    FROM impl.tblKorisnik AS k
    INNER JOIN impl.tblClan AS c ON c.Id = k.Id_clana;
GO

-- =====================================================
-- 9. spec.vw_UCESCE_IGRACA
--    Pregled učešća igrača sa spojenim podacima o turniru.
-- =====================================================
CREATE OR ALTER VIEW spec.vw_UCESCE_IGRACA
WITH ENCRYPTION
AS
    SELECT
        [IdIgraca]        = u.Id_igraca,
        [PoeniNaTurniru]  = u.Ukupan_broj_poena,
        [Plasman]         = u.Plasman,
        [IdTurnira]       = t.Id,
        [TurnirNaziv]     = t.Naziv,
        [DatumOdrzavanja] = t.Datum_odrzavanja,
        [NazivIgre]       = i.Naziv
    FROM impl.tblUcesce AS u
    INNER JOIN impl.tblTurnir AS t ON t.Id = u.Id_turnira
    INNER JOIN impl.tblIgra   AS i ON i.Id = t.Id_igre;
GO

-- =====================================================
-- 10. spec.vw_TURNIRI_ZA_MOD
--     Turniri filtrirani za prikaz po moderatoru.
-- =====================================================
CREATE OR ALTER VIEW spec.vw_TURNIRI_ZA_MOD
WITH ENCRYPTION
AS
    SELECT
        [Id]              = t.Id,
        [Naziv]           = t.Naziv,
        [DatumOdrzavanja] = t.Datum_odrzavanja,
        [NagradniFond]    = t.Nagradni_fond,
        [IdModeratora]    = t.Id_moderatora,
        [IgraNaziv]       = i.Naziv
    FROM impl.tblTurnir AS t
    INNER JOIN impl.tblIgra AS i ON i.Id = t.Id_igre;
GO

-- =====================================================
-- 11. spec.vw_PARTIJE
--     Detaljan prikaz partija sa imenima oba igrača.
-- =====================================================
CREATE OR ALTER VIEW spec.vw_PARTIJE
WITH ENCRYPTION
AS
    SELECT
        [RedniBroj]  = p.Redni_broj,
        [IdTurnira]  = p.Id_turnira,
        [Trajanje]   = p.Trajanje,
        [IdIgraca1]  = p.Igrac1,
        [Ime1]       = c1.Ime,
        [Prezime1]   = c1.Prezime,
        [PoeniBroj1] = p.Poeni_igrac1,
        [IdIgraca2]  = p.Igrac2,
        [Ime2]       = c2.Ime,
        [Prezime2]   = c2.Prezime,
        [PoeniBroj2] = p.Poeni_igrac2
    FROM impl.tblPartija AS p
    INNER JOIN impl.tblClan AS c1 ON c1.Id = p.Igrac1
    INNER JOIN impl.tblClan AS c2 ON c2.Id = p.Igrac2;
GO

PRINT '------------------------------------------------------------------';
PRINT N'  spec pogledi su kreirani - ' + FORMAT(GETDATE(), '', 'sr-latn-RS');
PRINT '------------------------------------------------------------------';
GO