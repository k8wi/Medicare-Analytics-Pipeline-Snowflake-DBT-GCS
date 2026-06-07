-- =====================================================
-- SECURITY & MASKING
-- =====================================================


-- -----------------------------------------------------
-- ROLES
-- -----------------------------------------------------

CREATE ROLE IF NOT EXISTS HEALTHCARE_ANALYST;

CREATE ROLE IF NOT EXISTS HEALTHCARE_ADMIN;



-- -----------------------------------------------------
-- MASKING POLICY
-- -----------------------------------------------------

CREATE OR REPLACE MASKING POLICY mask_provider_name
AS (val STRING)
RETURNS STRING ->

CASE
    WHEN CURRENT_ROLE() IN (
        'ACCOUNTADMIN',
        'HEALTHCARE_ADMIN'
    )
    THEN val

    ELSE 'REDACTED'
END;



-- -----------------------------------------------------
-- SECURE VIEW
-- -----------------------------------------------------

CREATE OR REPLACE SECURE VIEW
CMS_DW.ANALYTICS.V_PROVIDER_SECURE
AS

SELECT

    provider_key,

    provider_name,

    specialty,

    state,

    city

FROM CMS_DW.ANALYTICS.DIM_PROVIDER_CURRENT;



-- -----------------------------------------------------
-- APPLY MASKING
-- -----------------------------------------------------

ALTER TABLE CMS_DW.ANALYTICS.DIM_PROVIDER_CURRENT
MODIFY COLUMN provider_name
SET MASKING POLICY mask_provider_name;



-- -----------------------------------------------------
-- ROLE GRANTS
-- -----------------------------------------------------

GRANT USAGE
ON DATABASE CMS_DW
TO ROLE HEALTHCARE_ANALYST;


GRANT USAGE
ON SCHEMA CMS_DW.ANALYTICS
TO ROLE HEALTHCARE_ANALYST;


GRANT SELECT
ON VIEW CMS_DW.ANALYTICS.V_PROVIDER_SECURE
TO ROLE HEALTHCARE_ANALYST;



GRANT ROLE HEALTHCARE_ANALYST
TO USER YOUR_USERNAME;