<<<<<<< HEAD
# Power BI: Daten aus Snowflake laden

## Voraussetzungen

- Benutzer `NHANES_POWERBI` mit Rolle `NHANES_REPORT` (siehe `snowflake/01_admin/07_powerbi_access.sql`)
- Privater Schlüssel `nhanes_powerbi_key.p8` (liegt lokal, **nicht im Repo**)
- Serveradresse:
  ```sql
  SELECT LOWER(CURRENT_ORGANIZATION_NAME() || '-' || CURRENT_ACCOUNT_NAME())
         || '.snowflakecomputing.com';
  ```

## Verbinden

1. **Daten abrufen** --› **Snowflake** --› **Verbinden**
2. Eintragen:

   | Feld | Wert |
   |---|---|
   | Server | `<org>-<account>.snowflakecomputing.com` |
   | Warehouse | `NHANES_WH` |
   | Rolle (erweiterte Optionen) | `NHANES_REPORT` |
   | Modus | **Importieren** |

3. Anmeldung: **KeyPair**
   - Benutzername: `NHANES_POWERBI`
   - Privater Schlüssel: kompletten Inhalt von `nhanes_powerbi_key.p8` einfügen (inkl. `BEGIN`/`END`-Zeilen)

4. Navigator: `NHANES_DB` --› `ANALYTICS` --› die 8 Tabellen auswählen --› **Laden**


## Aktualisieren

**Start** --› **Aktualisieren**. Die Daten in Snowflake werden jeden Montag automatisch neu aufgebaut.
=======
# Power BI

## Ziel und Datengrundlage

Der Power-BI-Bericht ergänzt die Depressionsmedikamenten-Analyse um eine interaktive Auswertung der NHANES-Erhebungen von 2005 bis 2018. Er zeigt, wie sich PHQ-9-Werte zwischen Personengruppen unterscheiden und welche Antidepressiva die Befragten nach eigenen Angaben einnahmen.

## Fragestellungen der Power-BI-Auswertung

- **Depressive Symptome:** Wie verteilen sich die PHQ-9-Schweregrade und wie groß ist der gewichtete Anteil mit einem Score von mindestens 10?
- **Alter und Geschlecht:** Wie unterscheiden sich die durchschnittlichen PHQ-9-Werte und der Anteil ab 10 zwischen den Alters- und Geschlechtsgruppen?
- **Soziale Lage:** Wie unterscheiden sich die PHQ-9-Werte nach Beschäftigungsstatus, Bildung und Einkommen? Wie verändert sich der Anteil ab 10, wenn Einkommen gemeinsam mit Erwerbstätigkeit, Bildung oder Geschlecht betrachtet wird?
- **Gesundheit und Verhalten:** Wie unterscheiden sich die durchschnittlichen PHQ-9-Werte nach Häufigkeit der Schlafprobleme, Aktivitätsniveau, Raucherstatus und BMI-Kategorie? Die Frage zu Schlafproblemen geht selbst in den Gesamtscore ein.
- **Antidepressiva:** Welche Wirkstoffe wurden am häufigsten als eingenommen angegeben? Wie unterscheiden sich die PHQ-9-Scores mit und ohne berichtete Einnahme, und wie häufig wird die Einnahme in den einzelnen Schweregraden angegeben?
- **Zeitlicher Verlauf:** Wie haben sich der gewichtete Anteil mit PHQ-9 ab 10, die durchschnittlichen PHQ-9-Werte und die berichtete Antidepressiva-Einnahme über die sieben Erhebungszyklen entwickelt?

Ausgewählte Diagramme stellen gewichtete und ungewichtete Durchschnitte nebeneinander. Auf der Seite **PHQ-9 nach Personengruppen** lässt sich das Vergleichsmerkmal nach Themenbereich auswählen.
>>>>>>> b1d66d4 (Power-BI-Dokumentation hinzugefügt)
