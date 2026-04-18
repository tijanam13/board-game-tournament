/*
**  PROJEKAT:   PRP - Programiranje repozitorijuma podataka
**              PRIMER: Turnir
**  DATOTEKA:   03_KreiranjeTabela.sql
**  OPIS:       U bazi podataka [turnir] kreiraju se sve aplikacione tabele
**              i pomoćne tabele u šemi impl (privatni sloj ATP BP).
**
**              Aplikacione tabele:
**                impl.tblClan          → bazna tabela svih članova kluba
**                impl.tblKorisnik      → korisnički nalog (1:1 sa tblClan)
**                impl.tblIgrac         → specijalizacija člana: igrač
**                impl.tblModerator     → specijalizacija člana: moderator
**                impl.tblAdministrator → specijalizacija člana: administrator
**                impl.tblIgra          → katalog igara i ekspanzija
**                impl.tblTurnir        → turnir (vezuje igru i moderatora)
**                impl.tblPartija       → jedna runda između dva igrača
**                impl.tblUcesce        → evidencija učešća igrača na turniru
**
**              Pomoćne tabele i procedure:
**                impl.tblErrorLog     → log grešaka iz procedura
**                impl.tblErrorCatalog → centralizovani katalog poruka grešaka
**                impl.uprLogError     → privatna procedura za logovanje (DRY)
**
**  DATUM:      15.03.2026.
**  AUTORI:     Tijana Milosavljević 2022/0009 i Strahinja Mitov 2022/0022
**  MENTORI:    Prof. dr Saša D. Lazarević i Kristina S. Jovanović
*/

USE [turnir];
GO

-- ===================================
-- 1. Brisanje postojećih tabela 
-- ===================================
DROP TABLE IF EXISTS impl.tblUcesce;
DROP TABLE IF EXISTS impl.tblPartija;
DROP TABLE IF EXISTS impl.tblTurnir;
DROP TABLE IF EXISTS impl.tblIgrac;
DROP TABLE IF EXISTS impl.tblModerator;
DROP TABLE IF EXISTS impl.tblAdministrator;
DROP TABLE IF EXISTS impl.tblKorisnik;
DROP TABLE IF EXISTS impl.tblClan;
DROP TABLE IF EXISTS impl.tblIgra;
DROP TABLE IF EXISTS impl.tblErrorLog;
GO

-- ===================================================
-- 2. Kreiranje aplikacionih tabela u šemi impl
-- ===================================================

-- ===================================================
-- 2.1. impl.tblClan
--      Bazna tabela svih članova kluba.
--      Svaki član (igrač, moderator, administrator)
--      ima zapis ovde — specijalizacija je u
--      posebnim tabelama (tblIgrac, tblModerator,
--      tblAdministrator) vezanim FK na tblClan.Id.
--      Ime i Prezime moraju počinjati slovom (A-Z/a-z).
-- ===================================================
CREATE TABLE impl.tblClan (
    Id               INT           IDENTITY(1,1) PRIMARY KEY,
    Ime              NVARCHAR(50)  NOT NULL
                     CHECK (Ime LIKE '[A-Za-z]%'),     
    Prezime          NVARCHAR(50)  NOT NULL
                     CHECK (Prezime LIKE '[A-Za-z]%'), 
    Broj_telefona    NVARCHAR(50)  NOT NULL,
    Datum_uclanjenja DATETIME      NOT NULL DEFAULT GETDATE()
);
GO

-- ===================================================
-- 2.2. impl.tblKorisnik
--      Korisnički nalog — veza 1:1 sa tblClan.
--      Svaki član može imati tačno jedan nalog.
--      Korisnicko_ime je jedinstveno u celoj bazi.
--      Uloga određuje šta korisnik može da radi:
--        Igrac     → učestvuje na turnirima
--        Moderator → vodi turnire
--        Admin     → upravlja svim podacima
-- ===================================================
CREATE TABLE impl.tblKorisnik (
    Id_clana         INT          NOT NULL PRIMARY KEY
                     FOREIGN KEY REFERENCES impl.tblClan(Id),
    Korisnicko_ime   NVARCHAR(50) NOT NULL UNIQUE,
    Lozinka          NVARCHAR(50) NOT NULL,
    Uloga            NVARCHAR(20) NOT NULL
                     CHECK (Uloga IN ('Igrac', 'Moderator', 'Admin'))
);
GO

-- ===================================================
-- 2.3. impl.tblIgrac
--      Specijalizacija člana: igrač.
--      Izvedene vrednosti (ažurira triger trgAzurirajPoeneIRang):
--        Ostvareni_poeni = SUM(tblUcesce.Ukupan_broj_poena)
--        Rang se određuje automatski na osnovu ukupnih
--        poena (VPI: Recalculate):
--          [0,   100) → Bronza
--          [100, 300) → Srebro
--          [300, 600) → Zlato
--          [600,1000) → Platina
--          [1000, ∞)  → Dijamant
--      ON DELETE CASCADE: brisanjem člana brišu se
--      i njegovi podaci kao igrača.
-- ===================================================
CREATE TABLE impl.tblIgrac (
    Id_clana        INT           NOT NULL PRIMARY KEY
                    FOREIGN KEY REFERENCES impl.tblClan(Id)
                    ON UPDATE CASCADE ON DELETE CASCADE,
    Rang            NVARCHAR(20)  NOT NULL DEFAULT 'Bronza'
                    CHECK (Rang IN ('Bronza', 'Srebro', 'Zlato', 'Platina', 'Dijamant')),
    Ostvareni_poeni DECIMAL(10,2) NOT NULL DEFAULT 0  
                    CHECK (Ostvareni_poeni >= 0)
);
GO

-- ===================================================
-- 2.4. impl.tblModerator
--      Specijalizacija člana: moderator.
--      Broj_sertifikata je jedinstven — svaki
--      moderator ima sopstveni broj sertifikata.
--      ON DELETE CASCADE: brisanjem člana brišu se
--      i njegovi podaci kao moderatora.
-- ===================================================
CREATE TABLE impl.tblModerator (
    Id_clana         INT          NOT NULL PRIMARY KEY
                     FOREIGN KEY REFERENCES impl.tblClan(Id)
                     ON UPDATE CASCADE ON DELETE CASCADE,
    Broj_sertifikata NVARCHAR(50) NOT NULL UNIQUE
);
GO

-- ===================================================
-- 2.5. impl.tblAdministrator
--      Specijalizacija člana: administrator.
--      Broj_ugovora je jedinstven — svaki admin
--      ima sopstveni broj ugovora.
-- ===================================================
CREATE TABLE impl.tblAdministrator (
    Id_clana     INT          NOT NULL PRIMARY KEY
                 FOREIGN KEY REFERENCES impl.tblClan(Id),
    Broj_ugovora NVARCHAR(50) NOT NULL UNIQUE
);
GO

-- ===================================================
-- 2.6. impl.tblIgra
--      Katalog igara i njihovih ekspanzija.
--      Samoreferencijalni FK: Id_osnovne_igre
--      ukazuje na osnovnu igru ako je ova igra
--      ekspanzija. NULL → osnovna igra.
--      Primer: Blitz Šah je ekspanzija Šaha.
-- ===================================================
CREATE TABLE impl.tblIgra (
    Id              INT          IDENTITY(1,1) PRIMARY KEY,
    Naziv           NVARCHAR(50) NOT NULL,
    Kategorija      NVARCHAR(50) NOT NULL,
    Id_osnovne_igre INT          NULL                       
                    FOREIGN KEY REFERENCES impl.tblIgra(Id) 
);
GO

-- ===================================================
-- 2.7. impl.tblTurnir
--      Turnir vezuje jednu igru i jednog moderatora.
--      Nagradni_fond mora biti > 0 (VPI).
--      ON UPDATE CASCADE na Id_moderatora: ako se
--      promeni Id moderatora, automatski se ažurira
--      i ovde.
-- ===================================================
CREATE TABLE impl.tblTurnir (
    Id               INT            IDENTITY(1,1) PRIMARY KEY,
    Naziv            NVARCHAR(100)  NOT NULL,
    Nagradni_fond    DECIMAL(10,2)  NOT NULL
                     CHECK (Nagradni_fond > 0),
    Datum_odrzavanja DATETIME       NOT NULL,
    Id_igre          INT            NOT NULL
                     FOREIGN KEY REFERENCES impl.tblIgra(Id),
    Id_moderatora    INT            NOT NULL
                     FOREIGN KEY REFERENCES impl.tblModerator(Id_clana)
                     ON UPDATE CASCADE
);
GO

-- ===================================================
-- 2.8. impl.tblPartija
--      Jedna runda između dva igrača na turniru.
--      Složeni PK (Redni_broj, Id_turnira) —
--      redni broj je jedinstven unutar turnira.
--      Igrac1 i Igrac2 moraju biti različiti igrači
--      (CHK_Partija_RazlicitiIgraci).
--      ON DELETE CASCADE: brisanjem turnira brišu se
--      i sve partije tog turnira.
-- ===================================================
CREATE TABLE impl.tblPartija (
    Redni_broj   INT            NOT NULL,
    Id_turnira   INT            NOT NULL
                 FOREIGN KEY REFERENCES impl.tblTurnir(Id)
                 ON DELETE CASCADE,
    Trajanje     DECIMAL(10,2)  NOT NULL
                 CHECK (Trajanje > 0),               
    Igrac1       INT            NOT NULL
                 FOREIGN KEY REFERENCES impl.tblIgrac(Id_clana),
    Igrac2       INT            NOT NULL
                 FOREIGN KEY REFERENCES impl.tblIgrac(Id_clana),
    Poeni_igrac1 DECIMAL(10,2)  NOT NULL CHECK (Poeni_igrac1 >= 0),
    Poeni_igrac2 DECIMAL(10,2)  NOT NULL CHECK (Poeni_igrac2 >= 0),
    CONSTRAINT PK_Partija              PRIMARY KEY (Redni_broj, Id_turnira),
    CONSTRAINT CHK_Partija_RazlicitiIgraci CHECK (Igrac1 <> Igrac2) 
);
GO

-- ===================================================
-- 2.9. impl.tblUcesce
--      Evidencija učešća igrača na turniru.
--      Složeni PK (Id_turnira, Id_igraca) —
--      igrač može imati samo jedno učešće po turniru.
--      Izvedene vrednosti (ažuriraju se automatski
--      trigerom trgAzurirajPoeneIRang):
--        Ukupan_broj_poena = SUM poena iz svih partija
--        Plasman           = Pobednik / Gubitnik
--      ON DELETE CASCADE: brisanjem turnira brišu se
--      i sva učešća na tom turniru.
-- ===================================================
CREATE TABLE impl.tblUcesce (
    Id_turnira        INT           NOT NULL
                      FOREIGN KEY REFERENCES impl.tblTurnir(Id)
                      ON DELETE CASCADE,
    Id_igraca         INT           NOT NULL
                      FOREIGN KEY REFERENCES impl.tblIgrac(Id_clana),
    Ukupan_broj_poena DECIMAL(10,2) NOT NULL  
                      CHECK (Ukupan_broj_poena >= 0),
    Plasman           NVARCHAR(20)  NOT NULL
                      CHECK (Plasman IN ('Pobednik', 'Gubitnik')),
    CONSTRAINT PK_Ucesce PRIMARY KEY (Id_turnira, Id_igraca)
);
GO

-- ===================================================
-- 3. Kreiranje pomoćnih tabela i procedura
-- ===================================================

-- ===================================================
-- 3.1. impl.tblErrorLog
--      Log tabela za upis grešaka iz procedura.
--      Upisuje se isključivo preko impl.uprLogError
--      (DRY princip) — svi CATCH blokovi pozivaju
--      uprLogError umesto da direktno pišu ovde.
--      LogDate koristi SYSUTCDATETIME (UTC vreme) —
--      nezavisno od vremenskih zona servera.
--      LogUser beleži SQL login koji je izazvao grešku.
-- ===================================================
DROP TABLE IF EXISTS impl.tblErrorLog;
CREATE TABLE impl.tblErrorLog (
    LogId         INT            IDENTITY(1,1) PRIMARY KEY,
    ErrorNumber   INT            NULL,              
    ErrorMessage  NVARCHAR(4000) NULL,
    ProcedureName NVARCHAR(128)  NULL,              
    LogDate       DATETIME2      DEFAULT SYSUTCDATETIME(),
    LogUser       NVARCHAR(128)  DEFAULT SUSER_SNAME()
);
GO

-- ===================================================
-- 3.2. impl.tblErrorCatalog
--      Centralizovani katalog grešaka za DB Solution
--      [turnir]. Sadrži kodove i poruke grešaka koje
--      odgovaraju VPI i SPI tabelama iz dokumenta.
--      Nema hardkodovanih poruka u procedurama —
--      svaka procedura čita poruku odavde.
--
--      Kolone:
--        ErrorCode    → interni poslovni kod (1001+);
--                       sopstvena šema projekta [turnir];
--                       upisuje se u impl.tblErrorLog
--        SqlThrowCode → SQL Server THROW kompatibilan
--                       (>= 50000, SQL Server ograničenje)
--        Severity     → vrsta poruke iz VPI/SPI tabela:
--                         'Warn ' → upozorenje; operacija odbijena
--                         'Info ' → informacija; operacija odbijena
--                         'Error' → sistemska greška
--        ErrorMessage → tekst poruke iz VPI/SPI tabela
--
--      Šema internih kodova (ErrorCode):
--        10xx → vrednosna ograničenja ČLANA    (VPI)
--        20xx → strukturna ograničenja ČLANA   (SPI)
--        30xx → vrednosna ograničenja IGRE     (VPI)
--        40xx → strukturna ograničenja IGRE    (SPI)
--        50xx → vrednosna ograničenja TURNIRA  (VPI)
--        60xx → strukturna ograničenja TURNIRA (SPI)
--        90xx → sistemske greške
-- ===================================================
DROP TABLE IF EXISTS impl.tblErrorCatalog;
CREATE TABLE impl.tblErrorCatalog (
     ErrorCode    INT           NOT NULL
                  CONSTRAINT PK_tblErrorCatalog PRIMARY KEY
    ,SqlThrowCode INT           NOT NULL
                  CONSTRAINT CHK_tblErrorCatalog_SqlThrowCode
                  CHECK (SqlThrowCode >= 50000)     
    ,Severity     CHAR(5)       NOT NULL
                  CONSTRAINT CHK_tblErrorCatalog_Severity
                  CHECK (Severity IN ('Warn ', 'Info ', 'Error'))
    ,ErrorMessage NVARCHAR(400) NOT NULL
);
GO

-- ===================================================
-- 3.3. impl.uprLogError
--      Privatna pomoćna procedura za upis greške u
--      log tabelu impl.tblErrorLog.
--      Izdvojena u posebnu proceduru — DRY princip
--      (Don't Repeat Yourself): sve procedure pozivaju
--      ovu umesto da direktno pišu INSERT u tblErrorLog.
--      VAŽNO: ERROR_NUMBER() i ERROR_MESSAGE() važe
--      samo unutar CATCH bloka u kom su nastale i ne
--      prenose se u pozvane procedure. Zato ih
--      pozivalac hvata u lokalne promenljive odmah
--      na početku CATCH bloka i prosleđuje ih ovde
--      kao parametre.
--      Privatna procedura: impl sloj, nije izložena
--      višim slojevima (spec, api_*).
-- ===================================================
CREATE OR ALTER PROCEDURE impl.uprLogError
    @ErrorNumber   INT,
    @ErrorMessage  NVARCHAR(400),
    @ProcedureName NVARCHAR(256) 
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO impl.tblErrorLog (ErrorNumber, ErrorMessage, ProcedureName)
    VALUES (@ErrorNumber, @ErrorMessage, @ProcedureName);
END;
GO

PRINT '------------------------------------------------------------------';
PRINT N'  Tabele su kreirane - ' + FORMAT(GETDATE(), '', 'sr-latn-RS');
PRINT '------------------------------------------------------------------';
GO
