{{ config(
    materialized='view',
    tags=['staging']
) }}

with source as (

    select * from {{ source('raw', 'raw_claims') }}

),

renamed as (

    select
        claim_id,
        encounter_id,
        patient_id,
        payer,
        billed_cents,
        allowed_cents,
        paid_cents,
        denial_reason,
        submitted_at,
        adjudicated_at
    from source

)


select * from renamed