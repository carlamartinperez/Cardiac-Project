{{ config(
    materialized='table',
    database='DEV_GOLD_DB',
    schema='GOLD'
) }}

with exploraciones as (
    select * from {{ ref('silver_exploraciones') }}
),

pacientes as (
    select * from {{ ref('silver_pacientes') }}
),

sintomas as (
    select
        patient_id,
        symptom_code
    from {{ ref('silver_sintomas') }}
)

select
    -- PK
    e.exploration_id                                as exploration_key,

    -- FKs a dimensiones
    p.patient_id                                    as patient_key,
    gg.gene_id                                      as gen_key,
    gg.disease_id                                   as grupo_key,
    p.treatment_id                                  as treatment_key,
    e.exploration_date                              as time_key,
    s.symptom_code                                  as symptom_key,

    -- Métricas numéricas
    e.pvc_count,
    e.pvc_pct,
    e.ecg_risk_score,
    e.cmr_lvef,
    e.cmr_rvef,
    e.basal_hr,
    e.max_hr,
    e.mets,

    -- Métricas derivadas
    round((e.max_hr - e.basal_hr) / nullif(e.basal_hr, 0) * 100, 1)  as reserva_cronotropica,
    case
        when e.pvc_pct < 5  then 'bajo'
        when e.pvc_pct < 10 then 'medio'
        else                     'alto'
    end                                             as pvc_segmento,

    -- Flags arritmia
    e.ev_brd,
    e.ev_bri,
    e.nsvt,
    e.cmr_lge,

    -- Outcomes desnormalizados desde pacientes
    p.scd,
    p.cv_death,
    p.death,
    p.family_scd

from exploraciones e
join pacientes      p  on e.patient_id      = p.patient_id
join {{ ref('silver_gen_grupo') }} gg        on p.gene_group_id  = gg.gene_group_id
left join sintomas  s  on e.patient_id      = s.patient_id