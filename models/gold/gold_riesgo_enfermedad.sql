{{ config(
    materialized='table',
    database='DEV_GOLD_DB',
    schema='GOLD'
) }}

with base as (
    select
        g.disease_name,
        g.phenotype_name,
        p.scd,
        p.cv_death,
        p.death,
        p.has_icd
    from {{ ref('silver_exploraciones') }} r
    join {{ ref('snap_pacientes') }}  p on r.patient_id  = p.patient_id
    join {{ ref('silver_grupos') }}     g on r.disease_id  = g.disease_id
)

select
    disease_name,
    phenotype_name,
    count(*)                                                                   as total_pacientes,
    sum(case when scd      then 1 else 0 end)                                 as n_scd,
    sum(case when cv_death then 1 else 0 end)                                 as n_cv_death,
    sum(case when death    then 1 else 0 end)                                 as n_death,
    sum(case when has_icd  then 1 else 0 end)                                 as n_icd,
    round(sum(case when scd      then 1 else 0 end) * 100.0 / count(*), 1)   as tasa_scd,
    round(sum(case when cv_death then 1 else 0 end) * 100.0 / count(*), 1)   as tasa_cv_death,
    round(sum(case when death    then 1 else 0 end) * 100.0 / count(*), 1)   as tasa_death,
    round(sum(case when has_icd  then 1 else 0 end) * 100.0 / count(*), 1)   as tasa_icd
from base
group by disease_name, phenotype_name
order by tasa_scd desc