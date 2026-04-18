/*
**  PROJEKAT:   PRP - Programiranje repozitorijuma podataka
**              PRIMER: Turnir
**  DATOTEKA:   01_KreiranjeBaze.sql
**  OPIS:       Kreiranje baze podataka [turnir].
**              Kolacija Serbian_Latin_100_CS_AI obezbeđuje:
**                CS → Case Sensitive (razlikuje mala/velika slova)
**                AI → Accent Insensitive (ne razlikuje akcente)
**  DATUM:      15.03.2026.
**  AUTORI:     Tijana Milosavljević 2022/0009 i Strahinja Mitov 2022/0022
**  MENTORI:    Prof. dr Saša D. Lazarević i Kristina S. Jovanović
*/

USE master;
GO

-- ===================================================
-- 1. Kreiranje baze podataka [turnir]
--    Ako baza već postoji, postavlja se u SINGLE_USER
--    mod sa trenutnim ROLLBACK-om aktivnih konekcija,
--    pa se briše — čist ponovni pokretanje skripte.
-- ===================================================
IF EXISTS (SELECT * FROM sys.databases WHERE name = 'turnir')
BEGIN
    ALTER DATABASE [turnir] SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE [turnir];
END;
GO

CREATE DATABASE [turnir]
    COLLATE Serbian_Latin_100_CS_AI; 
GO

USE [turnir];
GO

PRINT '------------------------------------------------------------------';
PRINT N'  Baza podataka je kreirana - ' + FORMAT(GETDATE(), '', 'sr-latn-RS');
PRINT '------------------------------------------------------------------';
GO
