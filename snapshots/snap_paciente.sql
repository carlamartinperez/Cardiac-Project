{% snapshot snap_pacientes %}

{{
    config(
        target_database='DEV_SILVER_DB',
        target_schema='SILVER',
        unique_key='patient_id',
        strategy='check',
        check_cols=['nyha_id', 'treatment_id'],
        updated_at='current_timestamp'
    )
}}

select
    patient_id,
    nyha_id,
    gene_group_id,
    treatment_id,
    age,
    age_at_diagnosis,
    sex,
    family_scd,
    scd,
    cv_death,
    death
from {{ ref('silver_pacientes') }}

{% endsnapshot %}