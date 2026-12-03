-- PHQ-9-Depressionsscreening je Person, Zyklen 4-10 (2005-2018)
-- Messwerte des Screenings; Kategorien zum Filtern stehen in DIM_health_profile

WITH phq AS (

    SELECT * FROM {{ ref('int_phq9_score') }}

),

fragebogen AS (

    SELECT personen_id, kontakt_psych_fachkraft
    FROM {{ ref('stg_questionnaire') }}

)

SELECT
    phq.personen_id,
    phq.erhebungszyklus,

    -- Screening-Ergebnis
    phq.phq_score,
    phq.phq_vollstaendig,
    phq.depressive_symptome,
    phq.suizidgedanken,
    phq.phq_beeintraechtigung_alltag,

    -- Versorgung
    f.kontakt_psych_fachkraft,

    -- Einzelfragen (0 = gar nicht ... 3 = fast jeden Tag)
    phq.phq_interessenverlust,
    phq.phq_niedergeschlagenheit,
    phq.phq_schlafprobleme,
    phq.phq_muedigkeit,
    phq.phq_appetit,
    phq.phq_negative_selbstwahrnehmung,
    phq.phq_konzentration,
    phq.phq_psychomotorik,
    phq.phq_suizidgedanken

FROM phq
LEFT JOIN fragebogen f
    ON phq.personen_id = f.personen_id
WHERE phq.erhebungszyklus BETWEEN 4 AND 10