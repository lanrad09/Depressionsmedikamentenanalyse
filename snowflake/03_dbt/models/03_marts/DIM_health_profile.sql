-- Eine Zeile je Person, Zyklen 4-10: Gesundheitsmerkmale zum Filtern und Gruppieren.
--
-- Enthält Kategorien, keine Messwerte (die stehen in den Faktentabellen)
-- Depression und Antidepressiva stehen hier, damit sie in Power BI auch die Tabelle FCT_antidepressant_use filtern können
--
-- BMI-Kategorie nach WHO, nur für Erwachsene ab 20

WITH personen AS (

    SELECT personen_id, alter_jahre
    FROM {{ ref('stg_demographics') }}
    WHERE erhebungszyklus BETWEEN 4 AND 10

),

phq AS (

    SELECT personen_id, schweregrad, depressive_symptome
    FROM {{ ref('int_phq9_score') }}

),

antidepressiva AS (

    SELECT DISTINCT personen_id
    FROM {{ ref('int_antidepressants') }}

),

aktivitaet AS (

    SELECT personen_id, aktivitaetsniveau, who_empfehlung_erfuellt
    FROM {{ ref('int_physical_activity') }}

),

blutdruck AS (

    SELECT personen_id, blutdruck_erhoeht
    FROM {{ ref('int_blood_pressure') }}

),

koerper AS (

    SELECT personen_id, bmi
    FROM {{ ref('stg_response') }}

),

fragebogen AS (

    SELECT
        personen_id,
        gesundheitszustand_subjektiv,
        mind_100_zigaretten,
        raucherstatus_aktuell,
        diabetes,
        bluthochdruck,
        krebserkrankung,
        asthma
    FROM {{ ref('stg_questionnaire') }}

)

SELECT
    p.personen_id,

    -- Psychische Gesundheit
    COALESCE(phq.schweregrad, 'Nicht erhoben')              AS phq_schweregrad,
    phq.depressive_symptome,
    ad.personen_id IS NOT NULL                              AS nimmt_antidepressivum,
    CASE f.gesundheitszustand_subjektiv
        WHEN 1 THEN 'Ausgezeichnet'
        WHEN 2 THEN 'Sehr gut'
        WHEN 3 THEN 'Gut'
        WHEN 4 THEN 'Mittelmäßig'
        WHEN 5 THEN 'Schlecht'
    END                                                     AS gesundheitszustand,

    -- Lebensstil
    akt.aktivitaetsniveau,
    akt.who_empfehlung_erfuellt,
    CASE
        WHEN f.mind_100_zigaretten = FALSE      THEN 'Nie geraucht'
        WHEN f.raucherstatus_aktuell IN (1, 2)  THEN 'Raucher'
        WHEN f.raucherstatus_aktuell = 3        THEN 'Ehemaliger Raucher'
    END                                                     AS raucherstatus,

    -- Körper
    CASE
        WHEN p.alter_jahre < 20 OR k.bmi IS NULL THEN NULL
        WHEN k.bmi < 18.5 THEN 'Untergewicht'
        WHEN k.bmi < 25   THEN 'Normalgewicht'
        WHEN k.bmi < 30   THEN 'Übergewicht'
        ELSE 'Adipositas'
    END                                                     AS bmi_kategorie,
    bd.blutdruck_erhoeht,

    -- Vorerkrankungen
    f.diabetes = 1                                          AS diabetes_diagnose,
    f.bluthochdruck                                         AS bluthochdruck_diagnose,
    f.krebserkrankung                                       AS krebs_diagnose,
    f.asthma                                                AS asthma_diagnose

FROM personen p
LEFT JOIN phq ON p.personen_id = phq.personen_id
LEFT JOIN antidepressiva ad ON p.personen_id = ad.personen_id
LEFT JOIN aktivitaet akt ON p.personen_id = akt.personen_id
LEFT JOIN blutdruck bd ON p.personen_id = bd.personen_id
LEFT JOIN koerper k ON p.personen_id = k.personen_id
LEFT JOIN fragebogen f ON p.personen_id = f.personen_id