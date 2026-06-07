{% snapshot provider_snapshot %}

{{
    config(
        target_schema='analytics',

        unique_key='npi',

        strategy='check',

        check_cols=[
            'specialty',
            'state',
            'provider_name'
        ],

        invalidate_hard_deletes=True
    )
}}

SELECT

    npi,

    provider_name,

    specialty,

    state,

    city

FROM {{ ref('dim_provider_current') }}

{% endsnapshot %}