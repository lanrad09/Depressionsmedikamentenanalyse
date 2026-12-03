-- Eingenommene Antidepressiva, eine Zeile je Person und Antidepressivum, Zyklen 4-10
-- Name und Wirkstoffgruppe stehen in DIM_arzneimittel

SELECT
    personen_id,
    erhebungszyklus,
    arzneimittel_id,
    grund_depression,
    grund_icd10_1
FROM {{ ref('int_antidepressants') }}
WHERE erhebungszyklus BETWEEN 4 AND 10