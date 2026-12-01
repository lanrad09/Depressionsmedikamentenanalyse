# AWS-Infrastruktur

S3-Bucket für die NHANES-CSV-Dateien. Snowflake liest die Dateien wöchentlich
aus diesem Bucket und lädt sie in `NHANES_DB.RAW`.

## Zugriff

Snowflake erhält **keine Zugangsschlüssel**. Der Zugriff läuft ausschließlich über
eine IAM-Rolle, die Snowflake per Trust Policy mit External ID übernehmen darf.

## Bucket

| Einstellung | Wert |
|---|---|
| Name | `nhanes-reduced-raw-566294575792-eu-central-1-an  Info` |
| Region | gleiche Region wie der Snowflake-Account (eu-central-1) |
| Öffentlicher Zugriff | vollständig blockiert |
| Object Ownership | ACLs deaktiviert |
| Verschlüsselung | SSE-S3 |
| Versionierung | aus (Daten sind reproduzierbar) |
| Bucket Policy | nur TLS-Verbindungen erlaubt |
| Lifecycle | unvollständige Uploads nach 7 Tagen löschen |

## Ordnerstruktur

Pro Tabelle ein Ordner, darin nur die **aktuelle** Datei.
Neue Daten = Datei ersetzen; der nächste Wochenlauf lädt sie.

```
landing/
├── survey/                         # Erhebungsdaten
│   ├── demographics/
│   ├── medications/
│   ├── occupation/
│   ├── questionnaire/
│   ├── response/
│   └── weights/
└── reference/                      # Nachschlagetabellen
    ├── dictionary_categories/
    ├── dictionary_drug_codes/
    └── dictionary_variables/
```

## Dateien in diesem Ordner

| Datei | Zweck | Wo in AWS |
|---|---|---|
| `policies/s3-bucket-policy.json` | erzwingt TLS | S3 › Bucket › Permissions › Bucket policy |
| `policies/s3-lifecycle.json` | Aufräumregel | S3 › Bucket › Management › Lifecycle rules |
| `policies/snowflake-s3-read-policy.json` | Leserechte auf `landing/` | IAM-Policy `snowflake-nhanes-s3-read` |
| `policies/snowflake-trust-policy.json` | Vertrauensbeziehung zu Snowflake | IAM-Rolle `snowflake-nhanes-read` |


## Kosten

Wenige MB Speicher und vier Abrufe pro Monat: unter $0,01/Monat.
Datenübertragung zu Snowflake in derselben Region: kostenlos.