USE ROLE ACCOUNTADMIN;

-- Warehouse nutzen und starten/stoppen
GRANT USAGE, OPERATE ON WAREHOUSE NHANES_WH TO ROLE NHANES_ROLE;

-- Git-Anbindung im Workspace nutzen
GRANT USAGE ON INTEGRATION GIT_OAUTH_INT TO ROLE NHANES_ROLE;

-- Tasks ausführen (wöchentlicher Ladevorgang und dbt)
GRANT EXECUTE TASK ON ACCOUNT TO ROLE NHANES_ROLE;



-- Grants anschauen
-- SHOW GRANTS TO ROLE NHANES_ROLE;