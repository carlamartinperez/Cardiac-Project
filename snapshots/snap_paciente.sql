{% snapshot snap_pacientes %}

{{
    config(
        target_database='DEV_SILVER_DB',
        target_schema='SILVER',
        unique_key='patient_id',
        strategy='check',
        check_cols=['nyha_class', 'has_treatment', 'has_icd', 'sex', 'age'],
        updated_at='current_timestamp'
    )
}}

select
    patient_id,
    age,
    age_at_diagnosis,
    sex,
    has_treatment,
    nyha_class,
    scd,
    cv_death,
    death,
    has_icd,
    family_scd
from {{ ref('silver_pacientes') }}

{% endsnapshot %}