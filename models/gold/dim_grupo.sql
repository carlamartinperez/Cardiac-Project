{{ config(
    materialized='table',
    database='DEV_GOLD_DB',
    schema='GOLD'
) }}

select
    disease_id     as grupo_key,
    disease_name,
    phenotype_name
from {{ ref('silver_grupos') }}