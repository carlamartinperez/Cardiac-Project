{{ config(
    materialized='incremental',
    incremental_strategy='append',
    database='DEV_SILVER_DB',
    schema='SILVER',
    on_schema_change='fail'
) }}

with source as (
    select * from {{ ref('stg_bronze__resultados') }}
),

sintomas as (
    select
        {{ dbt_utils.generate_surrogate_key(['patient_number', 'recorded_at']) }} as symptom_id,
        cast(patient_number as integer)        as patient_id,
        recorded_at,
        try_to_number(symptoms_at_onset)       as symptom_code,
        case try_to_number(symptoms_at_onset)
            when 1 then 'Palpitations'
            when 2 then 'Ventricular tachycardia'
            when 3 then 'Heart failure'
            when 4 then 'Syncope'
            when 5 then 'Myopathy'
            when 6 then 'Asymptomatic'
            when 7 then 'Myocarditis-like'
        end                                    as symptom_label
    from source
    where symptoms_at_onset is not null
)

select * from sintomas

{% if is_incremental() %}
    where recorded_at > (select max(recorded_at) from {{ this }})
{% endif %}