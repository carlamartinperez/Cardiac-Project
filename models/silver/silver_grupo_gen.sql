{{ config(
    materialized='table',
    database='DEV_SILVER_DB',
    schema='SILVER'
) }}

select distinct
    disease_id,
    gene_id
from {{ ref('silver_pacientes') }}
where gene_id is not null