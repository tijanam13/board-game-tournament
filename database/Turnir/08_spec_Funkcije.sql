/*
**  PROJEKAT:   PRP - Programiranje repozitorijuma podataka
**              PRIMER: Turnir
**  DATOTEKA:   08_spec_Funkcije.sql
**  OPIS:       Kreiranje javnih funkcija u šemi spec.
**              spec funkcije su javni deo DB ADT —
**              delegiraju logiku impl funkcijama;
**              same ne sadrže implementaciju.
**              Koriste ih api_win procedure i pogledi.
**              Sve funkcije imaju WITH ENCRYPTION
**              (enkapsulacija impl sloja).
**
**              spec.fns_ProcenatPobeda   → skalarna: % pobeda igrača;
**                                          thin wrapper nad
**                                          impl.fnsProcenatPobeda
**              spec.fnt_StatistikaIgraca → tabelarna: puna statistika
**                                          igrača (BrojTurnira,
**                                          UkupnoPoena, BrojPobeda,
**                                          ProcenatPobeda); thin wrapper
**                                          nad impl.fntStatistikaIgraca
**
**  DATUM:      15.03.2026.
**  AUTORI:     Tijana Milosavljević 2022/0009 i Strahinja Mitov 2022/0022
**  MENTORI:    Prof. dr Saša D. Lazarević i Kristina S. Jovanović
*/

USE [turnir];
GO

-- ===================================================
-- 1. spec.fns_ProcenatPobeda
--    Javna skalarna funkcija — tanki omotač (thin
--    wrapper) nad impl.fnsProcenatPobeda.
--    Izlaže privatnu impl funkciju višim slojevima
--    (api_win) bez direktnog pristupa impl sloju.
--    WITH ENCRYPTION: skriva da delegira impl funkciji.
--    Vraća: DECIMAL(5,2) — procenat pobeda igrača
--    Javna funkcija: spec sloj (spec → impl).
-- ===================================================
CREATE OR ALTER FUNCTION spec.fns_ProcenatPobeda(@IdIgraca INT)
RETURNS DECIMAL(5,2)
WITH ENCRYPTION
AS
BEGIN
    RETURN impl.fnsProcenatPobeda(@IdIgraca);
END;
GO

SELECT spec.fns_ProcenatPobeda(1) AS ProcenatPobeda_Igrac1;
SELECT spec.fns_ProcenatPobeda(2) AS ProcenatPobeda_Igrac2;
GO

-- ===================================================
-- 2. spec.fnt_StatistikaIgraca
--    Javna tabelarna funkcija koja vraća kompletnu
--    statistiku igrača u jednom result setu.
--    Proširuje impl.fntStatistikaIgraca dodavanjem
--    kolone ProcenatPobeda (poziv impl.fnsProcenatPobeda).
--    Kolone result seta:
--      BrojTurnira    → ukupan broj učešća na turnirima
--      UkupnoPoena    → suma svih poena iz učešća
--      BrojPobeda     → broj učešća sa plasmanom Pobednik
--      ProcenatPobeda → % pobeda (impl.fnsProcenatPobeda)
--    WITH ENCRYPTION: skriva implementaciju.
--    Koristi je: spec.upr_VratiStatistikuIgraca →
--                api_win.IGRAC_VRATI_STATISTIKU
--    Javna funkcija: spec sloj (spec → impl).
-- ===================================================
CREATE OR ALTER FUNCTION spec.fnt_StatistikaIgraca(@IdIgraca INT)
RETURNS TABLE
WITH ENCRYPTION
AS
RETURN (
    SELECT
        s.BrojTurnira,
        s.UkupnoPoena,
        s.BrojPobeda,
        impl.fnsProcenatPobeda(@IdIgraca) AS ProcenatPobeda  
    FROM impl.fntStatistikaIgraca(@IdIgraca) AS s            
);
GO

SELECT * FROM spec.fnt_StatistikaIgraca(1);
GO

PRINT '------------------------------------------------------------------';
PRINT N'  spec funkcije su kreirane - ' + FORMAT(GETDATE(), '', 'sr-latn-RS');
PRINT '------------------------------------------------------------------';
GO
