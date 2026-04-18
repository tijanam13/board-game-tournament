/*
**  PROJEKAT:   PRP - Programiranje repozitorijuma podataka
**              PRIMER: Turnir
**  DATOTEKA:   02_KreiranjeSchemaIUloga.sql
**  OPIS:       Kreiranje šema, korisnika i aplikacionih uloga
**              u bazi podataka [turnir].
**
**              Šeme:
**                impl    → privatna implementacija ATP BP (tabele, trigeri,
**                          interne procedure i funkcije) — PRIVATE;
**                          nije dostupna aplikaciji direktno
**                spec    → javna specifikacija DB ADT (WITH ENCRYPTION);
**                          definiše šta ATP BP nudi — PUBLIC
**                api_win → API za Windows aplikaciju (WITH ENCRYPTION);
**                          jedina tačka pristupa za aplikaciju
**
**              Korisnici:
**                Tijana  → vlasnik impl i spec sloja (DbDeveloper);
**                          koristi se u EXECUTE AS u api_win procedurama
**                AppUser → vlasnik api_win sloja (DbApiDeveloper)
**
**              Uloge:
**                DataProviderWin → aplikaciona uloga (AppRole);
**                                  ima EXECUTE prava samo na api_win šemu;
**                                  aplikacija se prijavljuje ovom ulogom
**
**  DATUM:      15.03.2026.
**  AUTORI:     Tijana Milosavljević 2022/0009 i Strahinja Mitov 2022/0022
**  MENTORI:    Prof. dr Saša D. Lazarević i Kristina S. Jovanović
*/

USE [turnir];
GO

-- ===================================================
-- 1. Kreiranje šema
--    Svaka šema predstavlja jedan arhitekturni sloj.
--    Redosled: impl → spec → api_win
--    (viši sloj koristi niži, obrnuto nije dozvoljeno)
-- ===================================================
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'impl')
    EXEC('CREATE SCHEMA impl;'); 
GO
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'spec')
    EXEC('CREATE SCHEMA spec;'); 
GO
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'api_win')
    EXEC('CREATE SCHEMA api_win;'); 
GO

-- ===================================================
-- 2. Kreiranje korisnika
--    Korisnici su bez SQL Server logina (WITHOUT LOGIN)
--    jer se koriste isključivo za EXECUTE AS mehanizam
--    unutar baze — ne prijavljuju se direktno na server.
-- ===================================================
IF NOT EXISTS (SELECT * FROM sys.database_principals WHERE name = 'Tijana')
    CREATE USER [Tijana] WITHOUT LOGIN; 
GO
IF NOT EXISTS (SELECT * FROM sys.database_principals WHERE name = 'AppUser')
    CREATE USER [AppUser] WITHOUT LOGIN; 
GO

-- ===================================================
-- 3. Kreiranje aplikacione uloge i dodela prava
--    DataProviderWin je AppRole — aplikacija se
--    prijavljuje ovom ulogom putem sp_setapprole.
--    GRANT EXECUTE ON SCHEMA: daje pravo izvršavanja
--    svih procedura i funkcija u api_win šemi;
--    pogledi se posebno dodeljuju u 12_api_win.sql.
-- ===================================================
IF NOT EXISTS (SELECT * FROM sys.database_principals WHERE name = 'DataProviderWin')
    CREATE ROLE [DataProviderWin]; 
GO

GRANT EXECUTE ON SCHEMA::api_win TO DataProviderWin; 
GO

PRINT '------------------------------------------------------------------';
PRINT N'  Šeme, korisnici (Tijana, AppUser) i uloge su kreirani - ' + FORMAT(GETDATE(), '', 'sr-latn-RS');
PRINT '------------------------------------------------------------------';
GO
