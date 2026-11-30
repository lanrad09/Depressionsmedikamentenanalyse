# Snowflake-Infrastruktur

Alle Snowflake-Objekte dieses Projekts sind hier als Code definiert.
Die Skripte sind wiederholbar.

## Objekte

| Objekt | Typ | Zweck | Datei |
|---|---|---|---|
| GIT_OAUTH_INT | API-Integration | GitHub-Zugriff per OAuth | 00_bootstrap/01 |
| ... | ... | ... | ... |


## Reihenfolge (im Snowflake-Workspace ausführen)

| # | Datei | Rolle |
|---|---|---|
| 1 | `00_bootstrap/01_git_integration.sql` | ACCOUNTADMIN |
| 2 | ... | ... |


## Git-Anbindung

OAuth über die Snowflake GitHub App, keine Tokens oder Passwörter.
Repo: github.com/lanrad09/Depressionsmedikamentenanalyse.