{{ config(
    materialized='table',
    tags=['marts']
) }}with encounter_enriched as (

    select * from {{ ref('int_encounter_enriched') }}

)
,

departments as (

    select * from {{ ref('stg_departments') }}

)
,

final as (

    select
        encounter_enriched.encounter_id,
        encounter_enriched.patient_id,
        encounter_enriched.encounter_type,
        encounter_enriched.admission_date,
        encounter_enriched.discharge_date,
        encounter_enriched.attending_physician_id,
        encounter_enriched.primary_diagnosis_code,
        encounter_enriched.department_id,
        departments.department_name,
        departments.floor,
        departments.cost_center
    from encounter_enriched
    left join departments
        on encounter_enriched.department_id = departments.department_id

)

select * from final
