SELECT *

FROM {{ ref('fct_claims') }}

WHERE total_drug_cost < 0