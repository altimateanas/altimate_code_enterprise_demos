{{ config(
    materialized='table',
    schema='marts_pii',
    tags=['marts', 'pii', 'restricted'],
    meta={
        'contains_pii': true,
        'owner': 'data-governance',
        'compliance': 'HIPAA'
    }
) }}with patients as (

    select * from {{ ref('stg_patients') }}

)
,

encounters as (

    select * from {{ ref('stg_encounters') }}

)
,

diagnoses as (

    select * from {{ ref('stg_diagnoses') }}

)
,

medications as (

    select * from {{ ref('stg_medications') }}

)
,

lab_results as (

    select * from {{ ref('stg_lab_results') }}

)
,

final as (

    select
        -- Primary key

        -- Dimensions


        -- PII columns (restricted access)
        -- HIPAA: These fields require role-based access control
        full_name,
        ssn,
        date_of_birth,
        phone,
        email,
        address,
        diagnoses.diagnosis_code


    from patients
    left join encounters
        on patients.patient_id = encounters.patient_id
    left join diagnoses
        on encounters.encounter_id = diagnoses.encounter_id
    left join medications
        on encounters.encounter_id = medications.encounter_id
    left join lab_results
        on patients.patient_id = lab_results.patient_id

)

select * from final
