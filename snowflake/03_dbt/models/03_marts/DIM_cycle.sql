-- Eine Zeile je NHANES-Zyklus im Analysezeitraum (Zyklen 4-10, 2005-2018)

WITH zyklen AS (

    SELECT DISTINCT erhebungszyklus
    FROM {{ ref('stg_demographics') }}
    WHERE erhebungszyklus BETWEEN 4 AND 10

)

SELECT
    erhebungszyklus,
    1997 + 2 * erhebungszyklus                              AS startjahr,
    startjahr::varchar || '-' || (startjahr + 1)::varchar   AS zyklus_jahre,
    erhebungszyklus >= 5                                    AS aktivitaet_erhoben,
    erhebungszyklus >= 8                                    AS einnahmegrund_erhoben
FROM zyklen