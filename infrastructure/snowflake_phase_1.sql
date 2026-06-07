-- =====================================================
-- MEDICARE ANALYTICS PIPELINE
-- SNOWFLAKE INFRASTRUCTURE SETUP
-- =====================================================

-- -----------------------------------------------------
-- DATABASE
-- -----------------------------------------------------

CREATE DATABASE IF NOT EXISTS CMS_DW;


-- -----------------------------------------------------
-- SCHEMAS
-- -----------------------------------------------------

CREATE SCHEMA IF NOT EXISTS CMS_DW.RAW;

CREATE SCHEMA IF NOT EXISTS CMS_DW.STAGING;

CREATE SCHEMA IF NOT EXISTS CMS_DW.ANALYTICS;


-- -----------------------------------------------------
-- WAREHOUSE
-- -----------------------------------------------------

CREATE WAREHOUSE IF NOT EXISTS COMPUTE_WH
WITH
    WAREHOUSE_SIZE = 'MEDIUM'
    AUTO_SUSPEND = 60
    AUTO_RESUME = TRUE
    INITIALLY_SUSPENDED = TRUE;


-- -----------------------------------------------------
-- FILE FORMAT
-- -----------------------------------------------------

CREATE OR REPLACE FILE FORMAT CMS_DW.RAW.CSV_FORMAT
TYPE = CSV
FIELD_DELIMITER = ','
SKIP_HEADER = 1
FIELD_OPTIONALLY_ENCLOSED_BY = '"'
NULL_IF = ('NULL', 'null', '');



-- -----------------------------------------------------
-- GCS STORAGE INTEGRATION
-- -----------------------------------------------------

CREATE STORAGE INTEGRATION IF NOT EXISTS gcs_medicare_int
TYPE = EXTERNAL_STAGE
STORAGE_PROVIDER = GCS
ENABLED = TRUE
STORAGE_ALLOWED_LOCATIONS = (
    'gcs://YOUR_BUCKET_NAME/'
);



-- -----------------------------------------------------
-- EXTERNAL STAGE
-- -----------------------------------------------------

CREATE OR REPLACE STAGE CMS_DW.RAW.GCS_CMS_STAGE
URL = 'gcs://YOUR_BUCKET_NAME/'
STORAGE_INTEGRATION = gcs_medicare_int
FILE_FORMAT = CMS_DW.RAW.CSV_FORMAT;



-- -----------------------------------------------------
-- RAW LANDING TABLE
-- -----------------------------------------------------

CREATE OR REPLACE TABLE CMS_DW.RAW.RAW_PARTD_PRESCRIBERS (

    Prscrbr_NPI STRING,

    Prscrbr_Last_Org_Name STRING,

    Prscrbr_First_Name STRING,

    Prscrbr_City STRING,

    Prscrbr_State_Abrvtn STRING,

    Prscrbr_Type STRING,

    Brnd_Name STRING,

    Gnrc_Name STRING,

    Tot_Clms STRING,

    Tot_Benes STRING,

    Tot_30day_Fills STRING,

    Tot_Day_Suply STRING,

    Tot_Drug_Cst STRING
);



-- -----------------------------------------------------
-- COPY INTO RAW TABLE
-- -----------------------------------------------------

COPY INTO CMS_DW.RAW.RAW_PARTD_PRESCRIBERS
FROM @CMS_DW.RAW.GCS_CMS_STAGE
ON_ERROR = 'CONTINUE';



-- -----------------------------------------------------
-- VALIDATION
-- -----------------------------------------------------

SELECT COUNT(*) AS raw_row_count
FROM CMS_DW.RAW.RAW_PARTD_PRESCRIBERS;