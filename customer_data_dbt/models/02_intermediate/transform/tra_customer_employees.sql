--------------------------------------------
--BigQuery code for partitioning the table
--------------------------------------------
/*{{ config(
    materialized='table',
    partition_by={
        "field": "ingestion_date",
        "data_type": "date"
    }
) }}*/

--------------------------------------------
--SnowFlake code for partitioning the table
--------------------------------------------
/*{{ config(
    materialized='table',
    cluster_by=['ingestion_year','ingestion_month','ingestion_day']
) }}
*/

{{ config(materialized='table') }}

select 
    employees.id AS employee_id
    , privileges.privilege_id
    , employees.company
    , employees.last_name
    , employees.first_name
    , employees.email_address
    , employees.job_title
    , employees.business_phone
    , employees.home_phone
    , employees.mobile_phone
    , employees.fax_number
    , employees.address
    , employees.city
    , employees.state_province
    , employees.zip_postal_code
    , employees.country_region
    , employees.web_page
    , employees.notes
    , employees.attachments
    , employees.ingestion_year
    , employees.ingestion_month
    , employees.ingestion_day   
from {{ref('clean_employees')}} as employees
left join {{ref('clean_employee_privileges')}} as privileges on employees.id = privileges.employee_id



