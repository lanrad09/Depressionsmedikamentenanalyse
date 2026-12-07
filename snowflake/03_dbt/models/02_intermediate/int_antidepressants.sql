-- Eingenommene Antidepressiva, eine Zeile je Person und Antidepressivum
--
-- Fachliche Regeln:
--   Antidepressivum = Unterklasse 249 (ANTIDEPRESSANTS)
--   Einnahmegrund Depression = ICD-10 F32 (Episode), F33 (rezidivierend)

WITH antidepressiva AS (

    SELECT
        arzneimittel_id,
        arzneimittel_name,
        CASE
            WHEN klasse1_unter_id = 249 THEN klasse1_detail_name
            WHEN klasse2_unter_id = 249 THEN klasse2_detail_name
            WHEN klasse3_unter_id = 249 THEN klasse3_detail_name
            WHEN klasse4_unter_id = 249 THEN klasse4_detail_name
        END AS detailklasse
    FROM {{ ref('stg_dictionary_drug_codes') }}
    WHERE 249 IN (klasse1_unter_id, klasse2_unter_id, klasse3_unter_id, klasse4_unter_id)
    
)

SELECT
    m.personen_id,
    m.erhebungszyklus,
    m.arzneimittel_id,
    a.arzneimittel_name,

    -- Einnahmegrund (nur ab Zyklus 8, sonst NULL)
    m.grund_icd10_1,
    m.grund_icd10_2,
    m.grund_icd10_3,
    CASE
        WHEN m.erhebungszyklus < 8 THEN NULL
        ELSE COALESCE(
            m.grund_icd10_1 LIKE 'F32%' OR m.grund_icd10_1 LIKE 'F33%'
         OR m.grund_icd10_2 LIKE 'F32%' OR m.grund_icd10_2 LIKE 'F33%'
         OR m.grund_icd10_3 LIKE 'F32%' OR m.grund_icd10_3 LIKE 'F33%',
            FALSE
        )
    END AS grund_depression

FROM {{ ref('stg_medications') }} m
INNER JOIN antidepressiva a ON m.arzneimittel_id = a.arzneimittel_id