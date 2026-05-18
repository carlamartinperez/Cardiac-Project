{{ config(
    materialized='table',
    database='DEV_GOLD_DB',
    schema='GOLD'
) }}

select
    treatment_id   as treatment_key,
    has_icd,
    icd_type,
    bb,
    ivabradine,
    antiarrhythmics,
    vt_ablation,
    htx,
    pm_trc
from {{ ref('silver_tratamientos') }}