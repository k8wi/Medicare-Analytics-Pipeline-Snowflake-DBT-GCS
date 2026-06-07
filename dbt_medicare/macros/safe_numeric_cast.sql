{% macro safe_numeric_cast(
    column_name,
    data_type='DOUBLE',
    default_value=0
) %}

    COALESCE(

        TRY_CAST(
            NULLIF(
                TRIM({{ column_name }}),
                ''
            )
            AS {{ data_type }}
        ),

        {{ default_value }}

    )

{% endmacro %}