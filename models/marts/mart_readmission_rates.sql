{{ config(
    materialized='table',
    tags=['marts']
) }}with readmission_30day as (

    select * from {{ ref('int_readmission_30day') }}

)
,

encounter_enriched as (

    select * from {{ ref('int_encounter_enriched') }}

)
,

final as (

    select
        readmission_30day.encounter_id,
        readmission_30day.patient_id,
        readmission_30day.encounter_type,
        readmission_30day.admission_date,
        readmission_30day.discharge_date,
        readmission_30day.attending_physician_id,
        readmission_30day.primary_diagnosis_code,
        readmission_30day.department_id,
        encounter_enriched.encounter_id as enriched_encounter_id,
        encounter_enriched.encounter_type as enriched_encounter_type,
        encounter_enriched.admission_date as enriched_admission_date,
        encounter_enriched.discharge_date as enriched_discharge_date,
        encounter_enriched.attending_physician_id as enriched_attending_physician_id,
        encounter_enriched.primary_diagnosis_code as enriched_primary_diagnosis_code,
        encounter_enriched.department_id as enriched_department_id
    from readmission_30day
    left join encounter_enriched
        on readmission_30day.patient_id = encounter_enriched.patient_id

)

select * from final
