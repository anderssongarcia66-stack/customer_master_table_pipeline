{% macro cleanup_database() %}

    {{ log("Ejecutando cleanup_database()", info=True) }}
    {{ return([
        "DROP TABLE IF EXISTS proceso_northwind.dl_northwind.stg_customer",
        "DROP TABLE IF EXISTS proceso_northwind.dl_northwind.stg_employees",
        "DROP TABLE IF EXISTS proceso_northwind.dl_northwind.stg_employee_privileges",

        "DROP TABLE IF EXISTS proceso_northwind.dl_northwind.clean_customer",
        "DROP TABLE IF EXISTS proceso_northwind.dl_northwind.clean_employees",
        "DROP TABLE IF EXISTS proceso_northwind.dl_northwind.clean_employee_privileges",

        "DROP TABLE IF EXISTS proceso_northwind.dl_northwind.tra_customer_employees"
    ]) }}

{% endmacro %}