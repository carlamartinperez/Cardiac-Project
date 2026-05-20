{{ config(
    materialized='incremental',
    unique_key='exploration_id',
    incremental_strategy='merge'
) }}

with source as (
    select * from {{ ref('stg_bronze__resultados') }}

    {% if is_incremental() %}
        where recorded_at >= (select max(exploration_date) from {{ this }})
    {% endif %}
)

select
    -- PK
    {{ dbt_utils.generate_surrogate_key(['patient_number', 'recorded_at']) }} as exploration_id,

    -- FK
    cast(patient_number as integer)                                 as patient_id,

    -- Fecha
    recorded_at                                                     as exploration_date,

    -- Holter
    try_to_number(pvc_n)                                            as pvc_count,
    try_to_double(pvc_pct)                                          as pvc_pct,
    case when cast(nsvt as integer)    = 1 then true else false end as nsvt,
    case when cast(ev_brd as integer)  = 1 then true else false end as ev_brd,
    case when cast(ev_bri as integer)  = 1 then true else false end as ev_bri,
    try_to_double(ev_density)                                       as ev_density,

    -- ECG derivado
    (
        case when try_to_number(qtc_ms)      > 440 then 1 else 0 end
      + case when try_to_number(qrs_ms)      > 120 then 1 else 0 end
      + case when cast(epsilon as integer)   = 1   then 1 else 0 end
      + case when cast(low_voltage as integer) = 1 then 1 else 0 end
    )                                                               as ecg_risk_score,

    -- CMR
    case when cast(cmr_available as integer) = 1 then true else false end as cmr_available,
    try_to_double(lvef_1)                                           as cmr_lvef,
    case when cast(lge as integer)     = 1 then true else false end as cmr_lge,
    try_to_double(lvedvi)                                           as cmr_lvedvi,
    try_to_double(rvef_1)                                           as cmr_rvef,

    -- Ergometría
    try_to_double(basal_hr)                                         as basal_hr,
    try_to_double(maximum_hr)                                       as max_hr,
    try_to_double(maximum_hr_predicted)                             as max_hr_pct,
    try_to_double(mets)                                             as mets

from source
where patient_number is not null