{{ config(
    materialized='table',
    database='DEV_GOLD_DB',
    schema='GOLD'
) }}

with base as (
    select
        g.gene_name,
        g.gene_family,
        p.scd,
        p.has_icd,
        p.cv_death,
        p.death
    from {{ ref('silver_exploraciones') }} r
    join {{ ref('snap_pacientes') }}  p on r.patient_id  = p.patient_id
    join {{ ref('silver_genes') }}      g on r.gene_id     = g.gene_id
    where g.gene_family != 'no_identificado'
)

select
    gene_name,
    gene_family,
    count(*)                                                as total_pacientes,
    sum(case when scd      then 1 else 0 end)              as n_scd,
    sum(case when has_icd  then 1 else 0 end)              as n_icd,
    sum(case when cv_death then 1 else 0 end)              as n_cv_death,
    sum(case when death    then 1 else 0 end)              as n_death,
    round(sum(case when scd      then 1 else 0 end) * 100.0 / count(*), 1) as tasa_scd,
    round(sum(case when has_icd  then 1 else 0 end) * 100.0 / count(*), 1) as tasa_icd,
    round(sum(case when cv_death then 1 else 0 end) * 100.0 / count(*), 1) as tasa_cv_death,
    round(sum(case when death    then 1 else 0 end) * 100.0 / count(*), 1) as tasa_death
from base
group by gene_name, gene_family
order by tasa_scd desc