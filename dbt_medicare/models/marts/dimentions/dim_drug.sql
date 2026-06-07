{{ config(
    materialized='table'
) }}

SELECT DISTINCT

    {{ dbt_utils.generate_surrogate_key(
        ['drug_name', 'generic_name']
    ) }} AS drug_key,

    drug_name,

    generic_name,

    is_generic

FROM {{ ref('int_claim_metrics') }}

WHERE drug_name IS NOT NULL