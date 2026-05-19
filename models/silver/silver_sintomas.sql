with sintomas as (
    select * from (values
        (1, 'Palpitations'),
        (2, 'Ventricular tachycardia'),
        (3, 'Heart failure'),
        (4, 'Syncope'),
        (5, 'Myopathy'),
        (6, 'Asymptomatic'),
        (7, 'Myocarditis-like')
    ) as t(symptom_code, symptom_label)
)

select * from sintomas