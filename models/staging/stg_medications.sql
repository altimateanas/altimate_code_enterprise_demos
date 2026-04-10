{{ config(
    materialized='view',
    tags=['staging']
) }}

with source as (

    select * from {{ source('raw', 'raw_medications') }}

),

renamed as (

    select
        medication_id,
        encounter_id,
        ndc_code,
        medication_name,
        dosage,
        route,
        prescriber_id,
        start_date,
        stop_date
    from source

)


select * from renamed