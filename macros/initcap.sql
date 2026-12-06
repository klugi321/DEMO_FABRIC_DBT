{# "tREMBLAY " -> "Tremblay", "CÔTÉ" -> "Côté". Single-word values (first/last names). #}
{% macro initcap(col) -%}
upper(left(trim({{ col }}), 1)) + lower(substring(trim({{ col }}), 2, 200))
{%- endmacro %}
