{{ config(
    materialized='table',
    database='DEV_GOLD_DB',
    schema='GOLD'
) }}

with base as (
    select
        r.patient_id,
        p.sex,
        p.age,
        p.nyha_class,
        r.basal_hr,
        r.max_hr,
        round((r.max_hr - r.basal_hr) / nullif(r.basal_hr, 0) * 100, 1) as reserva_cronotropica
    from {{ ref('silver_exploraciones') }} r
    join {{ ref('snap_pacientes') }}  p on r.patient_id = p.patient_id
    where r.basal_hr is not null
      and r.max_hr   is not null
)

select
    nyha_class,
    count(*)                                      as total_pacientes,
    round(avg(reserva_cronotropica), 1)           as media_reserva,
    round(min(reserva_cronotropica), 1)           as min_reserva,
    round(max(reserva_cronotropica), 1)           as max_reserva
from base
where nyha_class is not null
group by nyha_class
order by nyha_class