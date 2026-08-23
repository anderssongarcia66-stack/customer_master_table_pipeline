{{config(materialized = 'table')}}

with data_employees as (
    select
        *
    from {{source('db_northwind', 'employees')}}
)
select 
    *,
    YEAR(GETDATE()) as ingestion_year,
    MONTH(GETDATE()) as ingestion_month,
    DAY(GETDATE()) as ingestion_day
from data_employees