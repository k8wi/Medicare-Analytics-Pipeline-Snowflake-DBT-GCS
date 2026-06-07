{% macro generate_provider_name(
    first_name,
    last_name
) %}

    CONCAT_WS(
        ', ',
        NULLIF(TRIM({{ last_name }}), ''),
        NULLIF(TRIM({{ first_name }}), '')
    )

{% endmacro %}