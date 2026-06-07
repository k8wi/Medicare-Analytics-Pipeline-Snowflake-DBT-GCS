{{ config(materialized='ephemeral') }}

SELECT

    npi,

    CONCAT_WS(
        ', ',
        last_name,
        first_name
    ) AS provider_name,

    specialty,

    state,

    city,

    CASE
        WHEN specialty IS NULL
        THEN 'UNKNOWN'
        ELSE specialty
    END AS normalized_specialty,

    CASE
        WHEN state IS NULL
        THEN 'UNKNOWN'
        ELSE state
    END AS normalized_state

FROM {{ ref('stg_prescribers') }}