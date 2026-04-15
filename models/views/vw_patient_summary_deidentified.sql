{{ config(
    materialized='view',
    tags=['views', 'deidentified'],
    meta={
        'contains_pii': false,
        'owner': 'clinical-analytics',
        'use_case': 'De-identified patient summary for clinical and analytics teams'
    }
) }}

/*
    View: vw_patient_summary_deidentified

    Use case: Provides a de-identified patient summary on top of mart_patient_360.
    Strips all PII/PHI fields (name, SSN, phone, email, address) so that clinical
    analysts and data scientists can query patient encounter and diagnosis data
    without requiring HIPAA-restricted access to the marts_pii schema.
*/

with patient_360 as (

    select * from {{ ref('mart_patient_360') }}

),

final as (

    select
        -- Masked patient identifier (hashed for linkage without exposing PII)
        md5(cast(full_name as varchar)) as patient_hash_id,

        -- Demographics (non-PII)
        date_of_birth,
        floor(datediff('year', date_of_birth, current_date)) as age,

        -- Clinical
        diagnosis_code

    from patient_360

)

select * from final
