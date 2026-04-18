/*
**  PROJEKAT:   PRP - Programiranje repozitorijuma podataka
**              PRIMER: Turnir
**  DATOTEKA:   05b_impl_Trigeri.sql
**  OPIS:       Kreiranje trigera u šemi impl.
**
**              impl.trgAzurirajPoeneIRang
**                Tabela:  impl.tblUcesce
**                Okidač:  AFTER INSERT, UPDATE, DELETE
**                Svrha:   Automatsko ažuriranje izvedenih vrednosti
**                         u tabeli impl.tblIgrac:
**                           - Ostvareni_poeni = SUM(Ukupan_broj_poena)
**                             iz svih učešća igrača (VPI: Recalculate)
**                           - Rang se automatski menja na osnovu
**                             ukupnih poena (VPI: Recalculate):
**                               [0,   100) → Bronza
**                               [100, 300) → Srebro
**                               [300, 600) → Zlato
**                               [600,1000) → Platina
**                               [1000, ∞)  → Dijamant
**
**              Arhitekturni kontekst:
**                impl sloj (privatni) — triger nije dostupan
**                aplikaciji direktno; aktivira se automatski
**                pri svakoj promeni u tblUcesce.
**
**              Odnos prema VPI tabeli:
**                Entitet  Atribut          Ograničenje   Akcija
**                IGRAC    Ostvareni_poeni  IgracPoeni    Recalculate
**                IGRAC    Rang             IgracRang     Recalculate
**
**  DATUM:      15.03.2026.
**  AUTORI:     Tijana Milosavljević 2022/0009 i Strahinja Mitov 2022/0022
**  MENTORI:    Prof. dr Saša D. Lazarević i Kristina S. Jovanović
*/

USE [turnir];
GO

-- ===================================================
-- 1. impl.trgAzurirajPoeneIRang
--    Triger koji ažurira izvedene vrednosti
--    Ostvareni_poeni i Rang u tblIgrac pri svakoj
--    promeni u tblUcesce (INSERT, UPDATE, DELETE).
--
--    Princip rada:
--      (1) Iz pseudo-tabela inserted i deleted
--          sakuplja Id-jeve svih pogođenih igrača
--          (UNION eliminiše duplikate).
--      (2) Za svakog pogođenog igrača ažurira
--          Ostvareni_poeni kao SUM svih učešća
--          i Rang prema pragovima iz VPI tabele.
--      ISNULL(..., 0): igrač bez ijednog učešća
--      dobija 0 poena umesto NULL.
--
--    Napomena: triger radi ispravno i za batch
--    INSERT/UPDATE/DELETE koji pogađa više igrača
--    odjednom — @PogodjeniIgraci TABLE sakuplja sve.
-- ===================================================
CREATE OR ALTER TRIGGER impl.trgAzurirajPoeneIRang
ON impl.tblUcesce
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @PogodjeniIgraci TABLE (Id_igraca INT);

    INSERT INTO @PogodjeniIgraci (Id_igraca)
    SELECT Id_igraca FROM inserted
    UNION
    SELECT Id_igraca FROM deleted;

    UPDATE impl.tblIgrac
    SET
        Ostvareni_poeni = ISNULL((
            SELECT SUM(u.Ukupan_broj_poena)
            FROM impl.tblUcesce AS u
            WHERE u.Id_igraca = impl.tblIgrac.Id_clana
        ), 0),  

        Rang = CASE
            WHEN ISNULL((
                SELECT SUM(u.Ukupan_broj_poena)
                FROM impl.tblUcesce AS u
                WHERE u.Id_igraca = impl.tblIgrac.Id_clana
            ), 0) >= 1000 THEN N'Dijamant'  
            WHEN ISNULL((
                SELECT SUM(u.Ukupan_broj_poena)
                FROM impl.tblUcesce AS u
                WHERE u.Id_igraca = impl.tblIgrac.Id_clana
            ), 0) >= 600  THEN N'Platina'   
            WHEN ISNULL((
                SELECT SUM(u.Ukupan_broj_poena)
                FROM impl.tblUcesce AS u
                WHERE u.Id_igraca = impl.tblIgrac.Id_clana
            ), 0) >= 300  THEN N'Zlato'     
            WHEN ISNULL((
                SELECT SUM(u.Ukupan_broj_poena)
                FROM impl.tblUcesce AS u
                WHERE u.Id_igraca = impl.tblIgrac.Id_clana
            ), 0) >= 100  THEN N'Srebro'   
            ELSE N'Bronza'                  
        END

    WHERE impl.tblIgrac.Id_clana IN (
        SELECT Id_igraca FROM @PogodjeniIgraci
    );
END;
GO

-- ===================================================
-- 2. Testovi trigera
-- ===================================================

PRINT N'Stanje pre — poeni i rang igrača:';
SELECT
    c.Ime + N' ' + c.Prezime AS Igrac,
    i.Ostvareni_poeni,
    i.Rang
FROM impl.tblIgrac AS i
JOIN impl.tblClan AS c ON c.Id = i.Id_clana
ORDER BY i.Ostvareni_poeni DESC;
GO

-- Test 1: INSERT — triger povećava poene i menja rang
PRINT N'Test 1: Dodaj učešće igraču Id=3 (Stefan, Bronza) sa 120 poena';
PRINT N'         Očekivano: poeni 30+120=150 → rang Srebro';
INSERT INTO impl.tblUcesce (Id_turnira, Id_igraca, Ukupan_broj_poena, Plasman)
VALUES (1, 3, 120.00, N'Gubitnik');
GO

PRINT N'Stanje posle INSERT — Stefan treba da ima Srebro:';
SELECT
    c.Ime + N' ' + c.Prezime AS Igrac,
    i.Ostvareni_poeni,
    i.Rang
FROM impl.tblIgrac AS i
JOIN impl.tblClan AS c ON c.Id = i.Id_clana
WHERE i.Id_clana = 3;
GO

-- Test 2: UPDATE — triger menja rang na višu kategoriju
PRINT N'Test 2: Ažuriraj poene igraču Id=1 (Marko) na 600';
PRINT N'         Očekivano: rang → Platina';
UPDATE impl.tblUcesce
SET Ukupan_broj_poena = 600.00
WHERE Id_turnira = 1 AND Id_igraca = 1;
GO

PRINT N'Stanje posle UPDATE — Marko treba da ima Platina:';
SELECT
    c.Ime + N' ' + c.Prezime AS Igrac,
    i.Ostvareni_poeni,
    i.Rang
FROM impl.tblIgrac AS i
JOIN impl.tblClan AS c ON c.Id = i.Id_clana
WHERE i.Id_clana = 1;
GO

-- Vraćanje originalnih vrednosti za dalje testove
UPDATE impl.tblUcesce
SET Ukupan_broj_poena = 120.00
WHERE Id_turnira = 1 AND Id_igraca = 1;

DELETE FROM impl.tblUcesce
WHERE Id_turnira = 1 AND Id_igraca = 3 AND Ukupan_broj_poena = 120.00;
GO

PRINT N'Finalno stanje — svi igrači:';
SELECT
    c.Ime + N' ' + c.Prezime AS Igrac,
    i.Ostvareni_poeni,
    i.Rang
FROM impl.tblIgrac AS i
JOIN impl.tblClan AS c ON c.Id = i.Id_clana
ORDER BY i.Ostvareni_poeni DESC;
GO

PRINT '------------------------------------------------------------------';
PRINT N'  impl triger je kreiran - ' + FORMAT(GETDATE(), '', 'sr-latn-RS');
PRINT '------------------------------------------------------------------';
GO
