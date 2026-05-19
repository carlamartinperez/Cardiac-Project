select distinct
    symptom_code    as symptom_key,
    symptom_label
from {{ ref('silver_sintomas') }}
where symptom_code is not null
order by symptom_code