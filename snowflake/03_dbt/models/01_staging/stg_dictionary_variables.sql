-- Fragetext und Herkunftsdatei je Variable und Zyklus
-- Eine Zeile je Variable und Zyklus

WITH quelle AS (
    SELECT * FROM {{ source('nhanes_raw', 'dictionary_variables') }}
)

SELECT
    "spalte_neu" || '_' || ROUND("erhebungszyklus")::int    AS variable_zyklus_id,
    "spalte_neu"                                            AS spalte,
    "variable"                                              AS nhanes_variable,
    ROUND("erhebungszyklus")::int                           AS erhebungszyklus,
    "datei"                                                 AS nhanes_datei,
    {{ html_dekodieren('"dateibeschreibung"') }}            AS dateibeschreibung,
    {{ html_dekodieren('"beschreibung"') }}                 AS fragetext,
    _source_file                                            AS quelldatei,
    _loaded_at                                              AS geladen_am
FROM quelle