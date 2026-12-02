USE ROLE ACCOUNTADMIN;

-- TRANSIENT: kein Fail-safe. Retention 0: kein Time Travel. = minimaler Speicher (private Demo-Kosten gering halten).
-- Hinweis: Ein versehentliches DROP ist damit nicht wiederherstellbar.
-- Die Daten lassen sich aber jederzeit aus S3 + Git neu aufbauen.
CREATE TRANSIENT DATABASE IF NOT EXISTS NHANES_DB
  DATA_RETENTION_TIME_IN_DAYS = 0
  COMMENT = 'Projektdaten NHANES-Analyse';

GRANT OWNERSHIP ON DATABASE NHANES_DB TO ROLE NHANES_ROLE COPY CURRENT GRANTS;