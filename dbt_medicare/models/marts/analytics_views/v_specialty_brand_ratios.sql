SELECT

    f.specialty,

    SUM(
        CASE
            WHEN d.is_generic = 'N'
            THEN f.claim_count
            ELSE 0
        END
    ) AS brand_claims,

    SUM(
        CASE
            WHEN d.is_generic = 'Y'
            THEN f.claim_count
            ELSE 0
        END
    ) AS generic_claims,

    ROUND(
        SUM(
            CASE
                WHEN d.is_generic = 'N'
                THEN f.claim_count
                ELSE 0
            END
        )
        /
        NULLIF(
            SUM(f.claim_count),
            0
        ),
        4
    ) AS brand_ratio

FROM {{ ref('fct_claims') }} f

INNER JOIN {{ ref('dim_drug') }} d
    ON f.drug_key = d.drug_key

GROUP BY f.specialty