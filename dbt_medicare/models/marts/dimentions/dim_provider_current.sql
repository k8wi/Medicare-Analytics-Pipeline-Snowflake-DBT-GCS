{{ config(
    materialized='table'
) }}

SELECT

    {{ dbt_utils.generate_surrogate_key(
        ['npi']
    ) }} AS provider_key,

    npi,

    provider_name,

    normalized_specialty AS specialty,

    normalized_state AS state,

    city

FROM {{ ref('int_provider_master') }}