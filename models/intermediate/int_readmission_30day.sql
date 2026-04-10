{{ config(
    materialized='table',
    tags=['intermediate', 'snowflake_dialect']
) }}with encounters as (

    select * from {{ ref('stg_encounters') }}

)
,

patients as (

    select * from {{ ref('stg_patients') }}

)
,

joined as (

    select
        encounters.*,
    from encounters
    left join patients
        on encounters.patient_id = patients.patient_id

)

select * from joined
