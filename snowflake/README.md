# Snowflake-Infrastruktur

Alle Snowflake-Objekte dieses Projekts sind hier als Code definiert.
Die Skripte sind wiederholbar: Sie verwenden `IF NOT EXISTS` bzw. `CREATE` + `ALTER` und lassen sich gefahrlos mehrfach ausführen.

## Ordnerstruktur

```
snowflake/
├── README.md
├── 00_bootstrap/
│   └── 01_git_integration.sql
├── 01_admin/
│   ├── 01_roles.sql
│   ├── 02_warehouse.sql
│   ├── 03_resource_monitor.sql
│   ├── 04_database.sql
│   └── 05_grants.sql
└── 99_teardown.sql
```

## Objekte

| Objekt | Typ | Zweck | Datei |
|---|---|---|---|
| GIT_OAUTH_INT | API-Integration | GitHub-Zugriff per OAuth | 00_bootstrap/01 |
| NHANES_ROLE | Rolle | Projektrolle nach Least-Privilege-Prinzip | 01_admin/01 |
| NHANES_WH | Warehouse | X-Small, Auto-Suspend 60 s, Timeout 10 min | 01_admin/02 |
| NHANES_DB | Transiente Datenbank | Projektdaten, ohne Time Travel/Fail-safe | 01_admin/03 |
| – | Berechtigungen (Grants) | Warehouse, Integration, Tasks für NHANES_ROLE | 01_admin/04 |
| NHANES_RM | Resource Monitor | harte Kostengrenze 2 Credits/Monat | 01_admin/05 |

## Reihenfolge (im Snowflake-Workspace ausführen)

| # | Datei | Rolle |
|---|---|---|
| 1 | `00_bootstrap/01_git_integration.sql` | ACCOUNTADMIN |
| 2 | `01_admin/01_roles.sql` | ACCOUNTADMIN |
| 3 | `01_admin/02_warehouse.sql` | ACCOUNTADMIN |
| 4 | `01_admin/03_resource_monitor.sql` | ACCOUNTADMIN |
| 5 | `01_admin/04_database.sql` | ACCOUNTADMIN |
| 6 | `01_admin/05_grants.sql` | ACCOUNTADMIN |

## Kostenkontrolle

| Maßnahme | Wirkung |
|---|---|
| Warehouse X-Small, startet pausiert | kleinste Größe (1 Credit/Stunde), kein Verbrauch beim Anlegen |
| `AUTO_SUSPEND = 60` | stoppt nach 60 s Leerlauf |
| `STATEMENT_TIMEOUT_IN_SECONDS = 600` | bricht Abfragen nach 10 Minuten ab |
| Resource Monitor 2 Credits/Monat | Benachrichtigung bei 50 %/80 %, Stopp bei 100 % |
| Transiente Datenbank, Retention 0 | kein Time Travel, kein Fail-safe, minimaler Speicher |
| Keine serverless Features | kein Snowpipe, keine Dynamic Tables, keine verdeckten Kosten |

Erwarteter Verbrauch bei wöchentlichem Pipeline-Lauf: ca. 0,6 Credits/Monat.

**Abbau:** `99_teardown.sql` entfernt Datenbank, Warehouse, Resource Monitor und Rolle.
Die Daten lassen sich jederzeit aus S3 und diesem Repo neu aufbauen.

## Git-Anbindung

OAuth über die Snowflake GitHub App, keine Tokens oder Passwörter.
Repo: github.com/lanrad09/Depressionsmedikamentenanalyse.