-- Eine Zeile je Person, Zyklen 4-10: Bildung, Einkommen, Beschäftigung, Versicherung

WITH personen AS (

    SELECT personen_id, bildung_erwachsene, einkommen_armutsgrenze_ratio
    FROM {{ ref('stg_demographics') }}
    WHERE erhebungszyklus BETWEEN 4 AND 10

),

beruf AS (

    SELECT personen_id, beschaeftigungsstatus
    FROM {{ ref('stg_occupation') }}

),

fragebogen AS (

    SELECT personen_id, krankenversicherung
    FROM {{ ref('stg_questionnaire') }}

)

SELECT
    p.personen_id,

    -- Bildung
    CASE p.bildung_erwachsene
        WHEN 1 THEN 'Unter 9. Klasse'
        WHEN 2 THEN '9.-11. Klasse'
        WHEN 3 THEN 'Highschool-Abschluss'
        WHEN 4 THEN 'College ohne Abschluss'
        WHEN 5 THEN 'College-Abschluss oder höher'
    END                                                     AS bildung,

    -- Einkommen
    p.einkommen_armutsgrenze_ratio,
    CASE
        WHEN p.einkommen_armutsgrenze_ratio IS NULL THEN NULL
        WHEN p.einkommen_armutsgrenze_ratio < 1     THEN 'Unter Armutsgrenze'
        WHEN p.einkommen_armutsgrenze_ratio < 2     THEN '1- bis 2-fach'
        WHEN p.einkommen_armutsgrenze_ratio < 4     THEN '2- bis 4-fach'
        ELSE '4-fach und mehr'
    END                                                     AS einkommensgruppe,

    -- Beschäftigung
    CASE b.beschaeftigungsstatus
        WHEN 1 THEN 'Arbeitend'
        WHEN 2 THEN 'Mit Arbeitsplatz, nicht bei der Arbeit'
        WHEN 3 THEN 'Arbeitssuchend'
        WHEN 4 THEN 'Nicht arbeitend'
    END                                                     AS beschaeftigungsstatus,
    b.beschaeftigungsstatus IN (1, 2)                       AS erwerbstaetig,

    -- Versicherung
    f.krankenversicherung

FROM personen p
LEFT JOIN beruf b       ON p.personen_id = b.personen_id
LEFT JOIN fragebogen f  ON p.personen_id = f.personen_id