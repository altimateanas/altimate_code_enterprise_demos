{{ config(
    materialized='table',
    tags=['marts']
) }}with claim_reconciliation as (

    select * from {{ ref('int_claim_reconciliation') }}

)
,

final as (

    select
        *
    from claim_reconciliation

)

select * from final
