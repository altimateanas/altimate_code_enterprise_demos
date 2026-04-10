{{ config(
    materialized='table',
    tags=['intermediate']
) }}with lab_results as (

    select * from {{ ref('stg_lab_results') }}

)
,

patients as (

    select * from {{ ref('stg_patients') }}

)
,

joined as (

    select
        lab_results.*,
    from lab_results
    left join patients
        on lab_results.patient_id = patients.patient_id

)

select * from joined
