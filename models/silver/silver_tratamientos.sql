{{ config(
    materialized='table',
    database='DEV_SILVER_DB',
    schema='SILVER'
) }}

select distinct
    {{ dbt_utils.generate_surrogate_key([
        'cast(icd as varchar)',
        'type_of_icd',
        'cast(bb as varchar)',
        'cast(ivabradine as varchar)',
        'cast(antiarrhythmics as varchar)',
        'cast(vt_ablation as varchar)',
        'cast(htx as varchar)',
        'cast(pm_trc as varchar)'
    ]) }}                                                        as treatment_id,

    case when cast(icd as integer)          = 1 then true else false end  as has_icd,
    type_of_icd                                                           as icd_type,
    case when cast(bb as integer)           = 1 then true else false end  as bb,
    case when cast(ivabradine as integer)   = 1 then true else false end  as ivabradine,
    case when cast(antiarrhythmics as integer) = 1 then true else false end as antiarrhythmics,
    case when cast(vt_ablation as integer)  = 1 then true else false end  as vt_ablation,
    case when cast(htx as integer)          = 1 then true else false end  as htx,
    case when cast(pm_trc as integer)       = 1 then true else false end  as pm_trc

from {{ ref('stg_bronze__resultados') }}
where patient_number is not null