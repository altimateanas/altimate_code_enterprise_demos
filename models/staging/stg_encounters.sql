{{ config(
    materialized='view',
    tags=['staging', 'snowflake_dialect']
) }}

with source as (

    select * from {{ source('raw', 'raw_encounters') }}

),

renamed as (

    select
        encounter_id,
        patient_id,
        encounter_type,
        admission_date,
        discharge_date,
        attending_physician_id,
        primary_diagnosis_code,
        department_id
    from source

)


select * from renamed