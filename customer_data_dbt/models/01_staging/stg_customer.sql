/*

---We can configure this in the profiles.yml file, but we can also configure it in the model itself. 
This is useful when we want to have different configurations for different models. 
In this case, we want to have a unique key for the stg_customer model, 
so we can use the config function to set the unique_key parameter.

{{ config(
    materialized='table',
    unique_key='customer_id',
    database='proceso_northwind'
) }}*/

{{ config(materialized='table') }}


with data_customer as (
    select
        *
    from {{source('db_northwind', 'customers')}}
)
select 
    *,
    YEAR(GETDATE()) as ingestion_year,
    MONTH(GETDATE()) as ingestion_month,
    DAY(GETDATE()) as ingestion_day
from data_customer






