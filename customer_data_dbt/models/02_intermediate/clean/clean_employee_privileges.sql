{{ config(materialized='table') }}

select 
     employee_id
    , privilege_id
    , ingestion_year
    , ingestion_month
    , ingestion_day          
from {{ref('stg_employee_privileges')}}