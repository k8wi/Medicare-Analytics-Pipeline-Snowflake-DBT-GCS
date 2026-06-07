WITH yearly_agg AS (

    SELECT

        d.drug_name,

        f.reporting_year,

        SUM(f.claim_count) AS total_claims

    FROM {{ ref('fct_claims') }} f

    INNER JOIN {{ ref('dim_drug') }} d
        ON f.drug_key = d.drug_key

    GROUP BY
        d.drug_name,
        f.reporting_year

),

final AS (

    SELECT

        drug_name,

        reporting_year,

        total_claims,

        LAG(total_claims) OVER (
            PARTITION BY drug_name
            ORDER BY reporting_year
        ) AS previous_year_claims

    FROM yearly_agg

)

SELECT

    drug_name,

    reporting_year,

    total_claims,

    previous_year_claims,

    ROUND(
        (
            (total_claims - previous_year_claims)
            /
            NULLIF(previous_year_claims, 0)
        ) * 100,
        2
    ) AS yoy_pct_change

FROM final