-- Eine Zeile je Antidepressivum, das im Analysezeitraum eingenommen wurde

SELECT DISTINCT
    arzneimittel_id,
    arzneimittel_name
FROM {{ ref('int_antidepressants') }}
WHERE erhebungszyklus BETWEEN 4 AND 10