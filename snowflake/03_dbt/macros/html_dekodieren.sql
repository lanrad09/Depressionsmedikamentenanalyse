-- Wandelt HTML-Zeichen aus den NHANES-Dokumentationsseiten in normale Zeichen um
-- &amp; wird zuletzt ersetzt, um Fehlumwandlungen zu verhindern

{% macro html_dekodieren(spalte) %}
    TRIM(
        REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(
            {{ spalte }},
            '&nbsp;', ' '),
            '&lt;', '<'),
            '&gt;', '>'),
            '&#39;', ''''),
            '&eacute;', 'é'),
            '&egrave;', 'è'),
            '&ouml;', 'ö'),
            '&amp;', '&')
    )
{% endmacro %}