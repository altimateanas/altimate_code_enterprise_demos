{{ config(
    materialized='view',
    tags=['staging']
) }}

with source as (

    select * from {{ source('raw', 'raw_patients') }}

),

renamed as (

    select
        patient_id,
        full_name,
        ssn,
        date_of_birth,
        phone,
        email,
        address,
        blood_type,
        insurance_id,
        created_at
    from source

)


select * from renamed