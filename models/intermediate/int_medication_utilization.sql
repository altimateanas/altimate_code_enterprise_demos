{{ config(
    materialized='table',
    tags=['intermediate']
) }}with medications as (

    select * from {{ ref('stg_medications') }}

)
,

encounters as (

    select * from {{ ref('stg_encounters') }}

)
,

providers as (

    select * from {{ ref('stg_providers') }}

)
,

joined as (

    select
        medications.*,
        encounters.patient_id
    from medications
    left join encounters
        on medications.encounter_id = encounters.encounter_id
    left join providers
        on medications.prescriber_id = providers.provider_id

)

select * from joined
