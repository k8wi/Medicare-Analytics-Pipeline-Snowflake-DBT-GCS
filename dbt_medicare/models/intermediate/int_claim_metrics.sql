{{ config(materialized='ephemeral') }}

SELECT

    npi,

    drug_name,

    generic_name,

    beneficiary_count,

    claim_count,

    total_30_day_fills,

    total_day_supply,

    total_drug_cost,

    CASE
        WHEN claim_count = 0
        THEN 0
        ELSE total_drug_cost / claim_count
    END AS avg_cost_per_claim,

    CASE
        WHEN beneficiary_count = 0
        THEN 0
        ELSE claim_count / beneficiary_count
    END AS claims_per_beneficiary,

    CASE
        WHEN drug_name = generic_name
        THEN 'Y'
        ELSE 'N'
    END AS is_generic

FROM {{ ref('stg_drug_claims') }}