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
        r.pvc_pct,
        r.pvc_count,
        r.ev_brd,
        case
            when r.pvc_pct < 5  then 'bajo'
            when r.pvc_pct < 10 then 'medio'
            else                     'alto'
        end as pvc_segmento
    from {{ ref('silver_exploraciones') }} r
    join {{ ref('snap_pacientes') }}  p on r.patient_id = p.patient_id
    where r.pvc_pct is not null
)

select
    pvc_segmento,
    count(*)                                                          as total_pacientes,
    sum(case when ev_brd then 1 else 0 end)                          as n_evbrd,
    round(sum(case when ev_brd then 1 else 0 end) * 100.0 / count(*), 1) as tasa_evbrd,
    round(avg(pvc_pct), 2)                                           as media_pvc_pct,
    round(avg(pvc_count), 0)                                         as media_pvc_count
from base
group by pvc_segmento
order by case pvc_segmento
    when 'bajo'  then 1
    when 'medio' then 2
    when 'alto'  then 3
end