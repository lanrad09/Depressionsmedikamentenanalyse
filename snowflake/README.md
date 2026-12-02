# Snowflake-Infrastruktur

Alle Snowflake-Objekte dieses Projekts sind hier als Code definiert.
Die Skripte sind wiederholbar: Sie verwenden `IF NOT EXISTS` bzw. `CREATE` + `ALTER` und lassen sich gefahrlos mehrfach ausführen.

## Ordnerstruktur

```
snowflake/
├── README.md
├── 00_bootstrap/
│   └── 01_git_integration.sql      # OAuth-Anbindung an GitHub
├── 01_admin/                       # Rolle: ACCOUNTADMIN
│   ├── 01_roles.sql
│   ├── 02_warehouse.sql
│   ├── 03_resource_monitor.sql
│   ├── 04_database.sql
│   ├── 05_grants.sql
│   └── 06_storage_integration.sql  # Zugriff auf S3
├── 02_project/                     # Rolle: NHANES_ROLE
│   ├── 01_schemas.sql
│   ├── 02_stage.sql
│   ├── 03_raw_tables.sql
│   ├── 04_load_procedure.sql
│   └── 05_task.sql
└── 99_teardown.sql
```

## Objekte
### Plattform (01_admin)
| Objekt | Typ | Zweck |
|---|---|---|
| GIT_OAUTH_INT | API-Integration | GitHub-Zugriff per OAuth |
| NHANES_ROLE | Rolle | Projektrolle nach Least-Privilege-Prinzip |
| NHANES_WH | Warehouse | X-Small, Auto-Suspend 60 s, Timeout 10 min |
| NHANES_DB | Transiente Datenbank | Projektdaten, ohne Time Travel/Fail-safe |
| – | Berechtigungen (Grants) | Warehouse, Integration, Tasks für NHANES_ROLE |
| NHANES_RM | Resource Monitor | harte Kostengrenze 2 Credits/Monat |
| NHANES_S3_INT | Storage Integration | Lesezugriff auf `s3://<bucket>/landing/` |

### Projekt (02_project)
| Objekt | Typ | Zweck |
|---|---|---|
| NHANES_DB.RAW | Schema | Rohdaten aus S3 |
| NHANES_DB.DEV | Schema | dbt-Entwicklung |
| NHANES_DB.ANALYTICS | Schema | dbt-Produktion, Quelle für Power BI |
| NHANES_DB.ORCHESTRATION | Schema | Prozeduren und Tasks |
| RAW.CSV_FF | Dateiformat | CSV mit Kopfzeile, Zuordnung per Spaltenname |
| RAW.S3_LANDING | Stage | Verweis auf die S3-Landing-Zone |
| ORCHESTRATION.LOAD_RAW | Prozedur | lädt alle 9 Tabellen in einer Transaktion neu |
| ORCHESTRATION.T_LOAD_RAW | Task | ruft LOAD_RAW montags um 06:00 Uhr auf |

### Rohdatentabellen (NHANES_DB.RAW)
| Tabelle | S3-Ordner | Gruppe |
|---|---|---|
| DEMOGRAPHICS | `survey/demographics/` | Erhebung |
| MEDICATIONS | `survey/medications/` | Erhebung |
| OCCUPATION | `survey/occupation/` | Erhebung |
| QUESTIONNAIRE | `survey/questionnaire/` | Erhebung |
| RESPONSE | `survey/response/` | Erhebung |
| WEIGHTS | `survey/weights/` | Erhebung |
| DICTIONARY_CATEGORIES | `reference/dictionary_categories/` | Nachschlagetabelle |
| DICTIONARY_DRUG_CODES | `reference/dictionary_drug_codes/` | Nachschlagetabelle |
| DICTIONARY_VARIABLES | `reference/dictionary_variables/` | Nachschlagetabelle |

Jede Tabelle enthält zwei zusätzliche technische Spalten:

| Spalte | Inhalt |
|---|---|
| `_SOURCE_FILE` | Pfad der Quelldatei in S3 |
| `_LOADED_AT` | Zeitpunkt des Ladevorgangs |

## Reihenfolge (im Snowflake-Workspace ausführen)

| # | Datei | Rolle | Warehouse |
|---|---|---|---|
| 1 | `00_bootstrap/01_git_integration.sql` | ACCOUNTADMIN | – |
| 2 | `01_admin/01_roles.sql` … `06_storage_integration.sql` | ACCOUNTADMIN | – |
| 3 | AWS: Trust Policy mit Werten aus `DESC INTEGRATION NHANES_S3_INT` aktualisieren | – | – |
| 4 | `02_project/01_schemas.sql`, `02_stage.sql` | NHANES_ROLE | – |
| 6 | `02_project/03_raw_tables.sql`, `04_load_procedure.sql` | NHANES_ROLE | NHANES_WH |
| 7 | Test: `CALL NHANES_DB.ORCHESTRATION.LOAD_RAW();` | NHANES_ROLE | NHANES_WH |
| 8 | `02_project/05_task.sql` | NHANES_ROLE | NHANES_WH |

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