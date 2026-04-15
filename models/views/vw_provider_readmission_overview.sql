{{ config(
    materialized='view',
    tags=['views']
) }}

/*
    View: vw_provider_readmission_overview

    Use case: Quick provider-level readmission summary for quality reporting.
    Aggregates encounter counts and readmission counts per provider from
    mart_provider_scorecard.
*/

with scorecard as (

    select * from {{ ref('mart_provider_scorecard') }}

),

final as (

    select
        attending_physician_id,
        primary_diagnosis_code,
        department_id,
        count(distinct encounter_id) as total_encounters,
        count(distinct readmission_encounter_id) as total_readmissions,
        round(
            count(distinct readmission_encounter_id)::numeric
            / nullif(count(distinct encounter_id), 0) * 100,
            2
        ) as readmission_rate_pct
    from scorecard
    group by
        attending_physician_id,
        primary_diagnosis_code,
        department_id

)

select * from final
