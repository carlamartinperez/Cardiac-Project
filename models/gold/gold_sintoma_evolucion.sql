{{ config(
    materialized='table',
    database='DEV_GOLD_DB',
    schema='GOLD'
) }}

with onset as (
    select
        u.patient_id,
        u.symptom_label as sintoma_inicio
    from {{ ref('silver_sintomas') }} u
    where u.moment = 'onset'
),

follow_up as (
    select
        u.patient_id,
        u.symptom_label as sintoma_followup
    from {{ ref('silver_sintomas') }} u
    where u.moment = 'follow_up'
),

base as (
    select
        o.sintoma_inicio,
        f.sintoma_followup,
        p.scd,
        p.cv_death,
        p.death
    from onset o
    join {{ ref('snap_pacientes') }} p on o.patient_id = p.patient_id
    left join follow_up              f on o.patient_id = f.patient_id
)

select
    sintoma_inicio,
    count(*)                                                                   as total_pacientes,
    sum(case when scd      then 1 else 0 end)                                 as n_scd,
    sum(case when cv_death then 1 else 0 end)                                 as n_cv_death,
    sum(case when death    then 1 else 0 end)                                 as n_death,
    round(sum(case when scd      then 1 else 0 end) * 100.0 / count(*), 1)   as tasa_scd,
    round(sum(case when cv_death then 1 else 0 end) * 100.0 / count(*), 1)   as tasa_cv_death,
    round(sum(case when death    then 1 else 0 end) * 100.0 / count(*), 1)   as tasa_death
from base
group by sintoma_inicio
order by tasa_scd desc