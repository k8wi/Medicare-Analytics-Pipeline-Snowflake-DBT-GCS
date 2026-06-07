WITH source_count AS (

    SELECT COUNT(*) AS row_count
    FROM {{ ref('stg_drug_claims') }}

),

fact_count AS (

    SELECT COUNT(*) AS row_count
    FROM {{ ref('fct_claims') }}

)

SELECT *

FROM source_count s
CROSS JOIN fact_count f

WHERE ABS(s.row_count - f.row_count) > 100