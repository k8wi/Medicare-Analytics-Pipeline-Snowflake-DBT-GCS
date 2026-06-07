WITH ranked_spend AS (

    SELECT

        provider.state,

        provider.provider_name,

        provider.specialty,

        SUM(f.total_drug_cost) AS total_spend,

        DENSE_RANK() OVER (
            PARTITION BY provider.state
            ORDER BY SUM(f.total_drug_cost) DESC
        ) AS spend_rank

    FROM {{ ref('fct_claims') }} f

    INNER JOIN {{ ref('dim_provider_current') }} provider
        ON f.provider_key = provider.provider_key

    GROUP BY
        provider.state,
        provider.provider_name,
        provider.specialty

)

SELECT *
FROM ranked_spend
WHERE spend_rank <= 10