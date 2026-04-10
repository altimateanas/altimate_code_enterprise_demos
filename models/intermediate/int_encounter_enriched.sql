{{ config(
    materialized='table',
    tags=['intermediate']
) }}with encounters as (

    select * from {{ ref('stg_encounters') }}

)
,

patients as (

    select * from {{ ref('stg_patients') }}

)
,

providers as (

    select * from {{ ref('stg_providers') }}

)
,

departments as (

    select * from {{ ref('stg_departments') }}

)
,

joined as (

    select
        encounters.*
    from encounters
    left join patients
        on encounters.patient_id = patients.patient_id
    left join providers
        on encounters.attending_physician_id = providers.provider_id
    left join departments
        on encounters.department_id = departments.department_id

)

select * from joined
