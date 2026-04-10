{{ config(
    materialized='view',
    tags=['staging']
) }}

with source as (

    select * from {{ source('raw', 'raw_departments') }}

),

renamed as (

    select
        department_id,
        department_name,
        floor,
        cost_center
    from source

)


select * from renamed