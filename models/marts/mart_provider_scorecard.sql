{{ config(
    materialized='table',
    tags=['marts']
) }}with encounter_enriched as (

    select * from {{ ref('int_encounter_enriched') }}

)
,

readmission_30day as (

    select * from {{ ref('int_readmission_30day') }}

)
,

medication_utilization as (

    select * from {{ ref('int_medication_utilization') }}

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
        readmission_30day.encounter_id as readmission_encounter_id,
        readmission_30day.encounter_type as readmission_encounter_type,
        readmission_30day.admission_date as readmission_admission_date,
        readmission_30day.discharge_date as readmission_discharge_date,
        readmission_30day.attending_physician_id as readmission_attending_physician_id,
        readmission_30day.primary_diagnosis_code as readmission_primary_diagnosis_code,
        readmission_30day.department_id as readmission_department_id,
        medication_utilization.encounter_id as medication_encounter_id
    from encounter_enriched
    left join readmission_30day
        on encounter_enriched.patient_id = readmission_30day.patient_id
    left join medication_utilization
        on encounter_enriched.patient_id = medication_utilization.patient_id

)

select * from final
