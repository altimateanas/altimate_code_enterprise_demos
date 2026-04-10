{{ config(
    materialized='table',
    tags=['intermediate']
) }}with claims as (

    select * from {{ ref('stg_claims') }}

)
,

encounters as (

    select * from {{ ref('stg_encounters') }}

)
,

procedures as (

    select * from {{ ref('stg_procedures') }}

)
,

joined as (

    select
        claims.*
    from claims
    left join encounters
        on claims.encounter_id = encounters.encounter_id
    left join procedures
        on claims.encounter_id = procedures.encounter_id

)

select * from joined
