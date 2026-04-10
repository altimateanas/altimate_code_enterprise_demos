{{ config(
    materialized='view',
    tags=['staging']
) }}

with source as (

    select * from {{ source('raw', 'raw_diagnoses') }}

),

renamed as (

    select
        diagnosis_id,
        encounter_id,
        diagnosis_code,
        description,
        is_primary,
        diagnosed_at
    from source

)


select * from renamed