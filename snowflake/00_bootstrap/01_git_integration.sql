-- =====================================================================
-- BOOTSTRAP: Git-Anbindung Snowflake <-> GitHub per OAuth
-- Einmalig als ACCOUNTADMIN ausführen.
--
-- Authentifizierung: Snowflake GitHub App (OAuth).
-- Voraussetzungen auf GitHub:
--   1. Repo-Besitzer (lanrad09) hat die App "Snowflake" (github.com/apps/snowflakedb)
--      installiert und Zugriff auf das Repo freigegeben.
--   2. Der eigene GitHub-Account ist Collaborator mit Schreibrechten.
--   3. Beim Anlegen des Workspace wurde die App mit dem eigenen Account autorisiert.
-- =====================================================================

USE ROLE ACCOUNTADMIN;

-- API INTEGRATION anlegen
CREATE API INTEGRATION IF NOT EXISTS GIT_OAUTH_INT
  API_PROVIDER = git_https_api
  API_ALLOWED_PREFIXES = ('https://github.com/lanrad09')
  API_USER_AUTHENTICATION = (TYPE = snowflake_github_app)
  ENABLED = TRUE;

-- Änderungen auch bei bestehender API INTEGRATION durchführen
ALTER API INTEGRATION GIT_OAUTH_INT SET
  API_ALLOWED_PREFIXES = ('https://github.com/lanrad09')
  COMMENT = 'GitHub-Zugriff per OAuth (Snowflake GitHub App) für Workspaces';

-- Details anzeigen
DESC INTEGRATION GIT_OAUTH_INT;