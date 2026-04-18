/*
**  PROJEKAT:   PRP - Programiranje repozitorijuma podataka
**              PRIMER: Turnir
**  DATOTEKA:   04_UnosDemoPodataka.sql
**  OPIS:       Unos demo podataka u sve tabele baze [turnir].
**
**              Struktura demo podataka:
**                7 članova: 3 igrača, 2 moderatora, 2 admina
**                5 igara:   3 osnovne igre, 2 ekspanzije
**                3 turnira, 4 partije, 6 učešća
**                36 poruka grešaka u impl.tblErrorCatalog
**
**  DATUM:      15.03.2026.
**  AUTORI:     Tijana Milosavljević 2022/0009 i Strahinja Mitov 2022/0022
**  MENTORI:    Prof. dr Saša D. Lazarević i Kristina S. Jovanović
*/

USE [turnir];
GO

-- ===================================================
-- 1. Brisanje postojećih podataka (redosled zbog FK)
-- ===================================================
DELETE FROM impl.tblUcesce;
DELETE FROM impl.tblPartija;
DELETE FROM impl.tblTurnir;
DELETE FROM impl.tblIgrac;
DELETE FROM impl.tblModerator;
DELETE FROM impl.tblAdministrator;
DELETE FROM impl.tblKorisnik;
DELETE FROM impl.tblClan;
DELETE FROM impl.tblIgra;
GO

-- ===================================================
-- 2. Unos demo podataka u aplikacione tabele
-- ===================================================

SET IDENTITY_INSERT impl.tblClan ON;
INSERT INTO impl.tblClan (Id, Ime, Prezime, Broj_telefona, Datum_uclanjenja) VALUES
(1, N'Marko',  N'Petrovic',    N'060-111-1111', '2023-01-10'),  
(2, N'Ana',    N'Jovanovic',   N'061-222-2222', '2023-02-15'),  
(3, N'Stefan', N'Nikolic',     N'062-333-3333', '2023-03-20'),  
(4, N'Jelena', N'Ilic',        N'063-444-4444', '2023-04-05'), 
(5, N'Nikola', N'Djordjevic',  N'064-555-5555', '2023-05-12'), 
(6, N'Tamara', N'Milovanovic', N'065-666-6666', '2023-06-18'),  
(7, N'Milan',  N'Savic',       N'066-777-7777', '2023-07-22'); 
SET IDENTITY_INSERT impl.tblClan OFF;
GO

-- Korisnički nalozi (1:1 sa tblClan)
INSERT INTO impl.tblKorisnik (Id_clana, Korisnicko_ime, Lozinka, Uloga) VALUES
(1, N'marko.p',   N'pass123',  N'Igrac'),
(2, N'ana.j',     N'pass123',  N'Igrac'),
(3, N'stefan.n',  N'pass123',  N'Igrac'),
(4, N'jelena.i',  N'pass123',  N'Moderator'),
(5, N'nikola.dj', N'pass123',  N'Moderator'),
(6, N'tamara.m',  N'admin123', N'Admin'),
(7, N'milan.s',   N'admin123', N'Admin');
GO

-- Igrači (specijalizacija) — rang i poeni su početne vrednosti;
-- ažurirace se automatski trigerom trgAzurirajPoeneIRang
-- pri svakom INSERT/UPDATE/DELETE u tblUcesce
INSERT INTO impl.tblIgrac (Id_clana, Rang, Ostvareni_poeni) VALUES
(1, N'Zlato',  150.00), 
(2, N'Srebro',  85.50),  
(3, N'Bronza',  30.00);  
GO

-- Moderatori (specijalizacija)
INSERT INTO impl.tblModerator (Id_clana, Broj_sertifikata) VALUES
(4, N'CERT-2023-001'),  
(5, N'CERT-2023-002'); 
GO

-- Administratori (specijalizacija)
INSERT INTO impl.tblAdministrator (Id_clana, Broj_ugovora) VALUES
(6, N'UGV-2023-001'),  
(7, N'UGV-2023-002');   
GO

-- Igre: 3 osnovne igre i 2 ekspanzije
-- Id_osnovne_igre = NULL → osnovna igra
-- Id_osnovne_igre = N   → ekspanzija osnovne igre N
SET IDENTITY_INSERT impl.tblIgra ON;
INSERT INTO impl.tblIgra (Id, Naziv, Kategorija, Id_osnovne_igre) VALUES
(1, N'Šah',           N'Strategija', NULL),  
(2, N'Blitz Šah',     N'Strategija', 1),     
(3, N'Monopoly',      N'Društvena',  NULL), 
(4, N'Monopoly Plus', N'Društvena',  3),     
(5, N'Scrabble',      N'Reči',       NULL);  
SET IDENTITY_INSERT impl.tblIgra OFF;
GO

-- Turniri: svaki vezuje jednu igru i jednog moderatora
SET IDENTITY_INSERT impl.tblTurnir ON;
INSERT INTO impl.tblTurnir (Id, Naziv, Nagradni_fond, Datum_odrzavanja, Id_igre, Id_moderatora) VALUES
(1, N'Prolecni Sah Turnir', 5000.00, '2025-03-15', 1, 4), 
(2, N'Blitz Sah Kup',       3000.00, '2025-04-20', 2, 5), 
(3, N'Monopoly Kup',        2000.00, '2025-05-10', 3, 4);  
SET IDENTITY_INSERT impl.tblTurnir OFF;
GO

-- Učešća: svaki igrač ima tačno jedno učešće po turniru
-- Ukupan_broj_poena i Plasman su usklađeni sa partijama ispod
INSERT INTO impl.tblUcesce (Id_turnira, Id_igraca, Ukupan_broj_poena, Plasman) VALUES
(1, 1, 120.00, N'Pobednik'),  
(1, 2,  80.00, N'Gubitnik'),  
(2, 2,  95.00, N'Pobednik'),  
(2, 3,  45.00, N'Gubitnik'),  
(3, 1,  70.00, N'Pobednik'),  
(3, 3,  55.00, N'Gubitnik');  
GO

-- Partije: složeni PK (Redni_broj, Id_turnira)
INSERT INTO impl.tblPartija
    (Redni_broj, Id_turnira, Trajanje, Igrac1, Igrac2, Poeni_igrac1, Poeni_igrac2) VALUES
(1, 1, 45.50, 1, 2, 30.00, 20.00),  
(2, 1, 38.25, 1, 2, 40.00, 25.00),  
(1, 2, 12.00, 2, 3, 35.00, 20.00),  
(1, 3, 60.00, 1, 3, 40.00, 30.00);  
GO

-- Provera broja redova po tabeli
SELECT N'tblClan'         AS Tabela, COUNT(*) AS BrojRedova FROM impl.tblClan          UNION ALL
SELECT N'tblKorisnik',               COUNT(*)               FROM impl.tblKorisnik       UNION ALL
SELECT N'tblIgrac',                  COUNT(*)               FROM impl.tblIgrac          UNION ALL
SELECT N'tblModerator',              COUNT(*)               FROM impl.tblModerator      UNION ALL
SELECT N'tblAdministrator',          COUNT(*)               FROM impl.tblAdministrator  UNION ALL
SELECT N'tblIgra',                   COUNT(*)               FROM impl.tblIgra           UNION ALL
SELECT N'tblTurnir',                 COUNT(*)               FROM impl.tblTurnir         UNION ALL
SELECT N'tblUcesce',                 COUNT(*)               FROM impl.tblUcesce         UNION ALL
SELECT N'tblPartija',                COUNT(*)               FROM impl.tblPartija;
GO

-- ===================================================
-- 3. Unos poruka grešaka u impl.tblErrorCatalog
--    Poruke su preuzete iz VPI i SPI tabela dokumenta.
--    Svaka procedura čita poruku odavde umesto da
--    ima hardkodovan tekst — centralizovano upravljanje.
--
--    Šema internih kodova (ErrorCode):
--      10xx → vrednosna ograničenja ČLANA    (VPI)
--      20xx → strukturna ograničenja ČLANA   (SPI)
--      30xx → vrednosna ograničenja IGRE     (VPI)
--      40xx → strukturna ograničenja IGRE    (SPI)
--      50xx → vrednosna ograničenja TURNIRA  (VPI)
--      60xx → strukturna ograničenja TURNIRA (SPI)
--      90xx → sistemske greške
-- ===================================================
DELETE FROM impl.tblErrorCatalog;
GO

INSERT INTO impl.tblErrorCatalog
    (ErrorCode, SqlThrowCode, Severity, ErrorMessage)
VALUES

-- 10xx: Vrednosna ograničenja ČLANA (VPI)
 (1001, 51001, 'Warn ', N'Ime člana je obavezno.')
,(1002, 51002, 'Warn ', N'Prezime člana je obavezno.')
,(1003, 51003, 'Warn ', N'Korisničko ime je obavezno.')
,(1004, 51004, 'Warn ', N'Lozinka je obavezna.')
,(1005, 51005, 'Warn ', N'Uloga mora biti: Igrac, Moderator ili Admin.')
,(1006, 51006, 'Warn ', N'Ime ne sme biti prazno.')

-- 20xx: Strukturna ograničenja ČLANA (SPI)
,(2001, 52001, 'Warn ', N'Korisničko ime je već zauzeto.')
,(2002, 52002, 'Warn ', N'Broj sertifikata je obavezan za moderatora.')
,(2003, 52003, 'Warn ', N'Broj ugovora je obavezan za administratora.')
,(2004, 52004, 'Info ', N'Navedeni član ne postoji.')
,(2005, 52005, 'Warn ', N'Uloga se ne može promeniti — igrač ima evidentirana učešća.')
,(2006, 52006, 'Warn ', N'Uloga se ne može promeniti — moderator vodi turnire.')
,(2007, 52007, 'Warn ', N'Ne možete obrisati igrača koji ima evidentirana učešća na turnirima.')
,(2008, 52008, 'Warn ', N'Ne možete obrisati moderatora koji vodi turnire.')

-- 30xx: Vrednosna ograničenja IGRE (VPI)
,(3001, 53001, 'Warn ', N'Naziv igre je obavezan.')
,(3002, 53002, 'Warn ', N'Kategorija igre je obavezna.')

-- 40xx: Strukturna ograničenja IGRE (SPI)
,(4001, 54001, 'Warn ', N'Igra sa tim nazivom već postoji.')
,(4002, 54002, 'Info ', N'Navedena osnovna igra ne postoji.')
,(4003, 54003, 'Info ', N'Igra koju pokušavate da izmenite ne postoji.')
,(4004, 54004, 'Warn ', N'Ne možete obrisati igru jer postoje ekspanzije vezane za nju.')
,(4005, 54005, 'Warn ', N'Ne možete obrisati igru koja je korišćena u turnirima.')
,(4006, 54006, 'Info ', N'Igra koju želite da obrišete ne postoji.')

-- 50xx: Vrednosna ograničenja TURNIRA/PARTIJE (VPI)
,(5001, 55001, 'Warn ', N'Naziv turnira je obavezan.')
,(5002, 55002, 'Warn ', N'Nagradni fond mora biti veći od nule.')
,(5003, 55003, 'Warn ', N'Trajanje partije mora biti veće od nule.')
,(5004, 55004, 'Warn ', N'Igrač 1 i Igrač 2 ne smeju biti ista osoba.')
,(5005, 55005, 'Warn ', N'Korisničko ime i lozinka su obavezni.')

-- 60xx: Strukturna ograničenja TURNIRA (SPI)
,(6001, 56001, 'Info ', N'Navedena igra ne postoji.')
,(6002, 56002, 'Info ', N'Navedeni moderator ne postoji.')
,(6003, 56003, 'Info ', N'Turnir ne postoji.')
,(6004, 56004, 'Info ', N'Navedeni turnir ne postoji.')
,(6005, 56005, 'Info ', N'Igrač 1 ne postoji.')
,(6006, 56006, 'Info ', N'Igrač 2 ne postoji.')
,(6007, 56007, 'Info ', N'Turnir koji želite da obrišete ne postoji.')
,(6008, 56008, 'Info ', N'Turnir sa navedenim ID-jem ne postoji.')

-- 90xx: Sistemske greške
,(9001, 59001, 'Error', N'Operacija nije uspela — nijedan red nije ubačen.');
GO

-- Provera kataloga
SELECT ErrorCode, SqlThrowCode, Severity, ErrorMessage
FROM impl.tblErrorCatalog
ORDER BY ErrorCode;
GO

PRINT '------------------------------------------------------------------';
PRINT N'  Demo podaci su uneti - ' + FORMAT(GETDATE(), '', 'sr-latn-RS');
PRINT '------------------------------------------------------------------';
GO
