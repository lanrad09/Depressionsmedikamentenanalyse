USE ROLE ACCOUNTADMIN;

-- Projektrolle: besitzt die NHANES-Daten, darf das Warehouse nutzen.
CREATE ROLE IF NOT EXISTS NHANES_ROLE
  COMMENT = 'Projektrolle NHANES-Analyse';
GRANT ROLE NHANES_ROLE TO ROLE SYSADMIN;