SELECT *

FROM {{ ref('fct_claims') }}

WHERE npi IS NULL