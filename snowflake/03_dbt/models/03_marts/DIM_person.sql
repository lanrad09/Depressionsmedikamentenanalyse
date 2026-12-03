-- Eine Zeile je Person, Zyklen 4-10 (2005-2018): Demografie
--
-- gewicht_analyse: Untersuchungsgewicht geteilt durch 7 zusammengefasste Zyklen
--   NHANES-Vorgabe für Auswertungen über mehrere Zyklen
--   Für Hochrechnungen auf die US-Bevölkerung immer dieses Gewicht verwenden

WITH personen AS (

    SELECT * FROM {{ ref('stg_demographics') }}
    WHERE erhebungszyklus BETWEEN 4 AND 10

),

gewichte AS (

    SELECT * FROM {{ ref('stg_weights') }}

)

SELECT
    p.personen_id,
    p.erhebungszyklus,

    -- Demografie
    CASE p.geschlecht
        WHEN 1 THEN 'Männlich'
        WHEN 2 THEN 'Weiblich'
    END                                                     AS geschlecht,
    p.alter_jahre,
    CASE
        WHEN p.alter_jahre < 18 THEN 'unter 18'
        WHEN p.alter_jahre < 30 THEN '18-29'
        WHEN p.alter_jahre < 45 THEN '30-44'
        WHEN p.alter_jahre < 65 THEN '45-64'
        WHEN p.alter_jahre < 80 THEN '65-79'
        ELSE '80+'
    END                                                     AS altersgruppe,
    CASE p.ethnische_gruppe
        WHEN 1 THEN 'Mexikanisch-amerikanisch'
        WHEN 2 THEN 'Andere hispanisch'
        WHEN 3 THEN 'Nicht-hispanisch weiß'
        WHEN 4 THEN 'Nicht-hispanisch schwarz'
        WHEN 5 THEN 'Andere / mehrere'
    END                                                     AS ethnische_gruppe,
    CASE p.familienstand
        WHEN 1 THEN 'Verheiratet'
        WHEN 2 THEN 'Verwitwet'
        WHEN 3 THEN 'Geschieden'
        WHEN 4 THEN 'Getrennt lebend'
        WHEN 5 THEN 'Nie verheiratet'
        WHEN 6 THEN 'In Partnerschaft lebend'
    END                                                     AS familienstand,

    -- Stichprobe und Gewichtung
    g.untersucht,
    g.stichprobenschicht,
    g.psu,
    g.gewicht_untersuchung_2j / 7                           AS gewicht_analyse

FROM personen p
LEFT JOIN gewichte g ON p.personen_id = g.personen_id