{{ config(
    materialized='table',
    tags=['intermediate']
) }}with diagnoses as (

    select * from {{ ref('stg_diagnoses') }}

)
,

encounters as (

    select * from {{ ref('stg_encounters') }}

)
,

patients as (

    select * from {{ ref('stg_patients') }}

)
,

joined as (

    select
        diagnoses.*,
        encounters.patient_id
    from diagnoses
    left join encounters
        on diagnoses.encounter_id = encounters.encounter_id
    left join patients
        on encounters.patient_id = patients.patient_id

)

select * from joined
