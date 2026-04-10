{{ config(
    materialized='view',
    tags=['staging']
) }}

with source as (

    select * from {{ source('raw', 'raw_procedures') }}

),

renamed as (

    select
        procedure_id,
        encounter_id,
        cpt_code,
        description,
        performing_physician_id,
        cost_cents,
        procedure_date
    from source

)


select * from renamed