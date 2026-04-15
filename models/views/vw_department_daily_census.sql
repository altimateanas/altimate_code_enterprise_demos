{{ config(
    materialized='view',
    tags=['views']
) }}

/*
    View: vw_department_daily_census

    Use case: Daily department occupancy snapshot for operations dashboards.
    Counts active patients per department on each calendar day based on
    admission and discharge dates from mart_department_utilization.
*/

with utilization as (

    select * from {{ ref('mart_department_utilization') }}

),

final as (

    select
        department_id,
        department_name,
        floor,
        cost_center,
        admission_date as census_date,
        count(distinct patient_id) as active_patients,
        count(distinct encounter_id) as active_encounters
    from utilization
    where discharge_date is null
       or discharge_date >= admission_date
    group by
        department_id,
        department_name,
        floor,
        cost_center,
        admission_date

)

select * from final
