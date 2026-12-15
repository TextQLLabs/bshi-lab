{% macro harborline_money(expression) -%}
round(safe_cast({{ expression }} as numeric), 2)
{%- endmacro %}
