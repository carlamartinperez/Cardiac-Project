{{ config(
    materialized='table',
    database='DEV_GOLD_DB',
    schema='GOLD'
) }}

select
    p.patient_id                    as patient_key,
    p.patient_id,
    p.age,
    p.sex,
    p.age_at_diagnosis,
    p.family_scd,
    n.nyha_label
from {{ ref('snap_pacientes') }}  p
left join {{ ref('silver_nyha') }}  n on p.nyha_id = n.nyha_id