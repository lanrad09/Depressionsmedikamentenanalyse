-- PHQ-9-Depressionsscreening je Person (Zyklen 4-10, nur wer mindestens eine Frage beantwortet hat)
--
-- Fachliche Regeln:
--   Score       = Summe der 9 Fragen (0-27), nur wenn ALLE 9 gültig beantwortet sind
--   Schweregrad = nach Kroenke et al. (2001): 0-4 minimal, 5-9 leicht, 10-14 mittel, 15-19 mittelschwer, 20-27 schwer
--   Depressive Symptome = Score ab 10 (gängiger Schwellenwert für ein positives Screening)
--   phq_beeintraechtigung_alltag ist eine Zusatzfrage und zählt NICHT zum Score

WITH fragebogen AS (

    SELECT
        personen_id,
        erhebungszyklus,
        phq_interessenverlust,
        phq_niedergeschlagenheit,
        phq_schlafprobleme,
        phq_muedigkeit,
        phq_appetit,
        phq_negative_selbstwahrnehmung,
        phq_konzentration,
        phq_psychomotorik,
        phq_suizidgedanken,
        phq_beeintraechtigung_alltag
    FROM {{ ref('stg_questionnaire') }}
    -- nur Personen mit mindestens einer beantworteten PHQ-Frage
    WHERE COALESCE(
        phq_interessenverlust, phq_niedergeschlagenheit, phq_schlafprobleme,
        phq_muedigkeit, phq_appetit, phq_negative_selbstwahrnehmung,
        phq_konzentration, phq_psychomotorik, phq_suizidgedanken
    ) IS NOT NULL
    
),

score AS (

    SELECT
        *,
        -- Summe wird automatisch NULL, sobald eine Frage NULL ist
        phq_interessenverlust + phq_niedergeschlagenheit + phq_schlafprobleme
          + phq_muedigkeit + phq_appetit + phq_negative_selbstwahrnehmung
          + phq_konzentration + phq_psychomotorik + phq_suizidgedanken
                                                            AS phq_score
    FROM fragebogen

)

SELECT
    personen_id,
    erhebungszyklus,
    phq_score,
    phq_score IS NOT NULL                                   AS phq_vollstaendig,
    CASE
        WHEN phq_score IS NULL THEN 'Unvollständig'
        WHEN phq_score <= 4    THEN 'Minimal'
        WHEN phq_score <= 9    THEN 'Leicht'
        WHEN phq_score <= 14   THEN 'Mittel'
        WHEN phq_score <= 19   THEN 'Mittelschwer'
        ELSE 'Schwer'
    END                                                     AS schweregrad,
    phq_score >= 10                                         AS depressive_symptome,
    phq_suizidgedanken > 0                                  AS suizidgedanken,
    phq_beeintraechtigung_alltag,

    -- Einzelfragen für Detailauswertungen
    phq_interessenverlust,
    phq_niedergeschlagenheit,
    phq_schlafprobleme,
    phq_muedigkeit,
    phq_appetit,
    phq_negative_selbstwahrnehmung,
    phq_konzentration,
    phq_psychomotorik,
    phq_suizidgedanken

FROM score