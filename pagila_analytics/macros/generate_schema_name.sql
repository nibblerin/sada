{#-
    One shared environment: a model with a custom schema (+schema in dbt_project.yml) goes
    to exactly that schema (STAGING, INTERMEDIATE, MARTS, ANALYTICS) inside the database of the
    active target. Models without a custom schema go to target.schema.
    To separate dev and prod later, point the two targets at different databases
    (for example ANALYTICS_DEV and ANALYTICS_PROD); this macro does not need to change.
-#}
{% macro generate_schema_name(custom_schema_name, node) -%}
    {%- if custom_schema_name is none -%}
        {{ target.schema | trim }}
    {%- else -%}
        {{ custom_schema_name | trim }}
    {%- endif -%}
{%- endmacro %}
