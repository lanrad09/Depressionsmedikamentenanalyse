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