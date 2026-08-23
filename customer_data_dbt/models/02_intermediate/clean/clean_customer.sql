{{ config(materialized='table') }}

select 
    id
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
from {{ref('stg_customer')}}
where job_title = 'Owner'











