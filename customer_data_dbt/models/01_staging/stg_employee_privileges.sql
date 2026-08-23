{{config(materialized = 'table')}}

with data_employee_privileges as (
    select
        *
    from {{source('db_northwind', 'employee_privileges')}}
)
select 
    *,
    YEAR(GETDATE()) as ingestion_year,
    MONTH(GETDATE()) as ingestion_month,
    DAY(GETDATE()) as ingestion_day
from data_employee_privileges