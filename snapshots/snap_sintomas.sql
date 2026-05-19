{% snapshot snap_sintomas %}

{{
    config(
        target_database='DEV_SILVER_DB',
        target_schema='SILVER',
        unique_key='patient_id',
        strategy='check',
        check_cols=['symptom_code'],
        updated_at='current_timestamp'
    )
}}

with source as (
    select * from {{ ref('stg_bronze__resultados') }}
)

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

{% endsnapshot %}