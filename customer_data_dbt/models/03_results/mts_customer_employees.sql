{{config(
  materialized = 'incremental', 
  unique_key = 'employee_id',
  post_hook = cleanup_database()
)}}


select 
    employee_id
    , privilege_id
    , company
    , last_name
    , first_name
    , email_address
    , job_title
    , business_phone
    , home_phone
    , mobile_phone
    , fax_number
    , address
    , city
    , state_province
    , zip_postal_code
    , country_region
    , web_page
    , notes
    , attachments
    , ingestion_year
    , ingestion_month
    , ingestion_day 
from {{ref('tra_customer_employees')}} 


{% if is_incremental() %}
  -- Solo traer registros cuyo employee_id no exista aún en la tabla destino
  where employee_id not in (select employee_id from {{ this }})
{% endif %}



/*
{% if is_incremental() %}

  -- Solo traer registros nuevos o modificados
  where ingestion_year >= (select max(ingestion_year) from {{ this }})
    and ingestion_month >= (select max(ingestion_month) from {{ this }})
    and ingestion_day >= (select max(ingestion_day) from {{ this }})
{% endif %}
*/