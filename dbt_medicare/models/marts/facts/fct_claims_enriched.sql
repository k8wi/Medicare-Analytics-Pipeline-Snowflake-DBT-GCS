{{ config(
    materialized='view'
) }}

SELECT

    claim_sk,

    provider_key,

    drug_key,

    npi,

    state,

    specialty,

    claim_count,

    beneficiary_count,

    total_drug_cost,

    total_day_supply,

    total_30_day_fills,

    avg_cost_per_claim,

    claims_per_beneficiary,

    reporting_year,

    CASE
        WHEN total_drug_cost < 0
        THEN 0
        ELSE total_drug_cost
    END AS clipped_cost,

    AVG(total_drug_cost)
        OVER () AS global_avg_cost,

    STDDEV(total_drug_cost)
        OVER () AS global_std_cost,

    CASE
        WHEN STDDEV(total_drug_cost) OVER () = 0
        THEN 0
        ELSE
            (
                total_drug_cost
                -
                AVG(total_drug_cost) OVER ()
            )
            /
            NULLIF(
                STDDEV(total_drug_cost) OVER (),
                0
            )
    END AS cost_z_score,

    LN(1 + total_drug_cost) AS log_cost

FROM {{ ref('fct_claims') }}