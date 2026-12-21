{# Integer date key, e.g. 2022-03-01 -> 20220301. Works on any adapter. #}
{% macro date_key(column) -%}
    cast(
        extract(year from {{ column }}) * 10000
        + extract(month from {{ column }}) * 100
        + extract(day from {{ column }}) as integer
    )
{%- endmacro %}

{# ISO day of week, Monday = 1 ... Sunday = 7 #}
{% macro iso_day_of_week(column) -%}
    {{ return(adapter.dispatch('iso_day_of_week', 'pagila_analytics')(column)) }}
{%- endmacro %}

{% macro default__iso_day_of_week(column) -%}
    extract(isodow from {{ column }})
{%- endmacro %}

{% macro snowflake__iso_day_of_week(column) -%}
    dayofweekiso({{ column }})
{%- endmacro %}

{# ISO week number #}
{% macro iso_week_of_year(column) -%}
    {{ return(adapter.dispatch('iso_week_of_year', 'pagila_analytics')(column)) }}
{%- endmacro %}

{% macro default__iso_week_of_year(column) -%}
    extract(week from {{ column }})
{%- endmacro %}

{% macro snowflake__iso_week_of_year(column) -%}
    weekiso({{ column }})
{%- endmacro %}
