-- Messwerte je Person, Zyklen 4-10: Körpermaße, Blutdruck, Labor, Aktivität
-- Kategorien aus diesen Bereichen (BMI-Kategorie, Blutdruck erhöht, Aktivitätsniveau) stehen in DIM_health_profile

WITH personen AS (

    SELECT personen_id, erhebungszyklus
    FROM {{ ref('stg_demographics') }}
    WHERE erhebungszyklus BETWEEN 4 AND 10

),

koerper AS (

    SELECT * FROM {{ ref('stg_response') }}

),

blutdruck AS (

    SELECT * FROM {{ ref('int_blood_pressure') }}

),

aktivitaet AS (

    SELECT * FROM {{ ref('int_physical_activity') }}

)

SELECT
    p.personen_id,
    p.erhebungszyklus,

    -- Körpermaße
    k.gewicht_kg,
    k.groesse_cm,
    k.bmi,
    k.bauchumfang_cm,

    -- Blutdruck (Mittelwert der Messungen)
    bd.blutdruck_sys_mittel,
    bd.blutdruck_dia_mittel,
    k.puls,

    -- Labor
    k.hba1c,
    k.cholesterin_gesamt,
    k.cholesterin_hdl,
    k.vitamin_d,

    -- Aktivität (ab Zyklus 5)
    akt.aktivitaet_min_woche_aequivalent,
    akt.sitzen_minuten_pro_tag

FROM personen p
LEFT JOIN koerper k ON p.personen_id = k.personen_id
LEFT JOIN blutdruck bd ON p.personen_id = bd.personen_id
LEFT JOIN aktivitaet akt ON p.personen_id = akt.personen_id