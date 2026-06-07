{{
    config(
        materialized='incremental',
        unique_key='claim_sk',
        on_schema_change='sync_all_columns'
    )
}}

WITH claims AS (

    SELECT *
    FROM {{ ref('int_claim_metrics') }}

),

provider AS (

    SELECT *
    FROM {{ ref('dim_provider_current') }}

),

drug AS (

    SELECT *
    FROM {{ ref('dim_drug') }}

),

joined AS (

    SELECT

        {{ dbt_utils.generate_surrogate_key([
            'claims.npi',
            'claims.drug_name',
            'claims.generic_name'
        ]) }} AS claim_sk,

        provider.provider_key,

        drug.drug_key,

        claims.npi,

        provider.state,

        provider.specialty,

        claims.claim_count,

        claims.beneficiary_count,

        claims.total_drug_cost,

        claims.total_day_supply,

        claims.total_30_day_fills,

        claims.avg_cost_per_claim,

        claims.claims_per_beneficiary,

        CURRENT_TIMESTAMP() AS load_timestamp,

        2026 AS reporting_year

    FROM claims

    INNER JOIN provider
        ON claims.npi = provider.npi

    INNER JOIN drug
        ON claims.drug_name = drug.drug_name
        AND claims.generic_name = drug.generic_name

)

SELECT *
FROM joined

{% if is_incremental() %}

WHERE load_timestamp >
(
    SELECT COALESCE(
        MAX(load_timestamp),
        '1900-01-01'
    )
    FROM {{ this }}
)

{% endif %}