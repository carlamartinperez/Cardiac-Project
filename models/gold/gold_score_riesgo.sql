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
        p.scd,
        p.death,
        p.cv_death,

        -- ECG (máx 2)
        case
            when r.ecg_risk_score >= 3 then 2
            when r.ecg_risk_score >= 1 then 1
            else 0
        end as score_ecg,

        -- Imagen (máx 2)
        case
            when r.cmr_lvef < 35 then 2
            when r.cmr_lvef < 50 then 1
            else 0
        end as score_imagen,

        -- Fibrosis (máx 2)
        case when r.cmr_lge    then 2 else 0 end as score_fibrosis,

        -- Arritmia (máx 2)
        case
            when r.pvc_pct > 10 then 2
            when r.pvc_pct > 5  then 1
            else 0
        end as score_arritmia,

        -- Historia familiar (máx 1)
        case when p.family_scd then 1 else 0 end as score_familia

    from {{ ref('silver_exploraciones') }} r
    join {{ ref('snap_pacientes') }}  p on r.patient_id = p.patient_id
),

scored as (
    select
        *,
        (score_ecg + score_imagen + score_fibrosis + score_arritmia + score_familia) as score_total,
        case
            when (score_ecg + score_imagen + score_fibrosis + score_arritmia + score_familia) <= 2 then 'bajo'
            when (score_ecg + score_imagen + score_fibrosis + score_arritmia + score_familia) <= 5 then 'medio'
            else 'alto'
        end as score_segmento
    from base
)

select
    score_segmento,
    count(*)                                                              as total_pacientes,
    round(avg(score_total), 1)                                           as media_score,
    sum(case when scd      then 1 else 0 end)                            as n_scd,
    sum(case when death    then 1 else 0 end)                            as n_death,
    sum(case when cv_death then 1 else 0 end)                            as n_cv_death,
    round(sum(case when scd      then 1 else 0 end) * 100.0 / count(*), 1) as tasa_scd,
    round(sum(case when death    then 1 else 0 end) * 100.0 / count(*), 1) as tasa_death,
    round(sum(case when cv_death then 1 else 0 end) * 100.0 / count(*), 1) as tasa_cv_death
from scored
group by score_segmento
order by case score_segmento
    when 'bajo'  then 1
    when 'medio' then 2
    when 'alto'  then 3
end