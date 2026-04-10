{{ config(
    materialized='view',
    tags=['staging']
) }}

with source as (

    select * from {{ source('raw', 'raw_lab_results') }}

),

renamed as (

    select
        lab_result_id,
        encounter_id,
        patient_id,
        loinc_code,
        test_name,
        result_value,
        units,
        reference_range,
        abnormal_flag,
        resulted_at
    from source

)


select * from renamed