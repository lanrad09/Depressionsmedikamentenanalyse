-- Als ACCOUNTADMIN ausführen
-- WICHTIG: IF NOT EXISTS statt CREATE OR REPLACE. Ein Replace erzeugt eine neue
-- External ID, dann passt die Trust Policy in AWS nicht mehr und der Zugriff bricht ab.
CREATE STORAGE INTEGRATION IF NOT EXISTS NHANES_S3_INT
  TYPE = EXTERNAL_STAGE
  STORAGE_PROVIDER = 'S3'
  ENABLED = TRUE
  STORAGE_AWS_ROLE_ARN = 'arn:aws:iam::566294575792:role/snowflake-nhanes-read'
  STORAGE_ALLOWED_LOCATIONS = ('s3://nhanes-reduced-raw-566294575792-eu-central-1-an/landing/')
  COMMENT = 'Lesezugriff auf /landing in AWS S3-Bucket';

GRANT USAGE ON INTEGRATION NHANES_S3_INT TO ROLE NHANES_ROLE;

-- Werte für die AWS Trust Policy auslesen:
--   STORAGE_AWS_IAM_USER_ARN und STORAGE_AWS_EXTERNAL_ID
DESC INTEGRATION NHANES_S3_INT;