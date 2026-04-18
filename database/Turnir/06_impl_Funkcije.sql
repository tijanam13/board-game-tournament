/*
**  PROJEKAT:   PRP - Programiranje repozitorijuma podataka
**              PRIMER: Turnir
**  DATOTEKA:   06_impl_Funkcije.sql
**  OPIS:       Kreiranje internih (privatnih) funkcija u šemi impl.
**              Ove funkcije koriste isključivo spec i impl objekti —
**              nisu direktno dostupne aplikaciji (nisu izložene
**              kroz api_win sloj).
**
**              impl.fnsProcenatPobeda   → skalarna funkcija:
**                                         procenat pobeda igrača
**              impl.fntStatistikaIgraca → tabelarna funkcija:
**                                         statistika igrača
**                                         (BrojTurnira, UkupnoPoena,
**                                          BrojPobeda)
**
**  DATUM:      15.03.2026.
**  AUTORI:     Tijana Milosavljević 2022/0009 i Strahinja Mitov 2022/0022
**  MENTORI:    Prof. dr Saša D. Lazarević i Kristina S. Jovanović
*/

USE [turnir];
GO

-- ===================================================
-- 1. impl.fnsProcenatPobeda
--    Privatna skalarna funkcija koja računa procenat
--    pobeda igrača na svim turnirima.
--    Formula: (BrojPobeda / UkupnoBrojTurnira) * 100
--    Posebni slučajevi:
--      - Igrač bez ijednog učešća → vraća 0.00
--        (sprečava deljenje nulom)
--    Vraća: DECIMAL(5,2) — procenat sa 2 decimale
--           (npr. 66.67 za 2 pobede od 3 turnira)
--    Koristi je: impl.fntStatistikaIgraca,
--                spec.fnt_StatistikaIgraca
--    Privatna funkcija: impl sloj (impl → impl).
-- ===================================================
CREATE OR ALTER FUNCTION impl.fnsProcenatPobeda(@IdIgraca INT)
RETURNS DECIMAL(5,2)
AS
BEGIN
    DECLARE @Ukupno INT,
            @Pobede INT,
            @Result DECIMAL(5,2);

    SELECT @Ukupno = COUNT(*)
    FROM impl.tblUcesce
    WHERE Id_igraca = @IdIgraca;

    SELECT @Pobede = COUNT(*)
    FROM impl.tblUcesce
    WHERE Id_igraca = @IdIgraca
      AND Plasman   = N'Pobednik';

    SET @Result = CASE
        WHEN ISNULL(@Ukupno, 0) = 0 THEN 0.00
        ELSE (CAST(@Pobede AS DECIMAL(18,2)) * 100.0) / @Ukupno
    END;

    RETURN @Result;
END;
GO

SELECT impl.fnsProcenatPobeda(1) AS ProcenatPobeda_Igrac1;
GO

-- ===================================================
-- 2. impl.fntStatistikaIgraca
--    Privatna tabelarna funkcija koja vraća statistiku
--    igrača sa jednim redom rezultata.
--    Kolone result seta:
--      BrojTurnira  → ukupan broj učešća na turnirima
--      UkupnoPoena  → suma svih poena iz učešća;
--                     ISNULL(..., 0) vraća 0 umesto
--                     NULL ako igrač nema učešća
--      BrojPobeda   → broj učešća sa plasmanom Pobednik
--    Napomena: ProcenatPobeda nije u ovoj funkciji —
--    dodaje ga spec.fnt_StatistikaIgraca pozivom
--    impl.fnsProcenatPobeda (razdvajanje odgovornosti).
--    Koristi je: spec.fnt_StatistikaIgraca
--    Privatna funkcija: impl sloj (impl → impl).
-- ===================================================
CREATE OR ALTER FUNCTION impl.fntStatistikaIgraca(@IdIgraca INT)
RETURNS TABLE
AS
RETURN (
    SELECT
        COUNT(*)                                               AS BrojTurnira,
        ISNULL(SUM(Ukupan_broj_poena), 0)                     AS UkupnoPoena,   
        SUM(CASE WHEN Plasman = N'Pobednik' THEN 1 ELSE 0 END) AS BrojPobeda
    FROM impl.tblUcesce
    WHERE Id_igraca = @IdIgraca
);
GO

SELECT * FROM impl.fntStatistikaIgraca(1);
GO

PRINT '------------------------------------------------------------------';
PRINT N'  impl funkcije su kreirane - ' + FORMAT(GETDATE(), '', 'sr-latn-RS');
PRINT '------------------------------------------------------------------';
GO
