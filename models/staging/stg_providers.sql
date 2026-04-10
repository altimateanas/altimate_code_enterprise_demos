{{ config(
    materialized='view',
    tags=['staging']
) }}

with source as (

    select * from {{ source('raw', 'raw_providers') }}

),

renamed as (

    select
        provider_id,
        full_name,
        specialty,
        department_id,
        credentials,
        hire_date
    from source

)


select * from renamed