# Cardiac Project — Pipeline de datos con dbt y Snowflake

## Descripción

Pipeline de datos clínicos construido con dbt sobre Snowflake para el análisis de 189 pacientes con cardiopatías hereditarias. El proyecto transforma datos crudos de exploraciones clínicas en marts analíticos orientados a la estratificación de riesgo cardiovascular.

El estudio incluye tres grupos de pacientes: MCAVI (Miocardiopatía Arritmogénica del Ventrículo Izquierdo), MCD (Miocardiopatía Dilatada) y grupo control (Sano).

---

## Arquitectura

El proyecto sigue una arquitectura medallion en tres capas sobre bases de datos independientes en Snowflake:

DEV_BRONZE_DB  →  DEV_SILVER_DB  →  DEV_GOLD_DB
(raw)            (modelo estrella)    (marts analíticos)

---

## Estructura del proyecto

cardiac_project/
├── models/
│   ├── bronze/
│   │   └── stg_bronze__resultados.sql
│   ├── silver/
│   │   ├── silver_pacientes.sql
│   │   ├── silver_grupos.sql
│   │   ├── silver_genes.sql
│   │   ├── silver_resultados.sql
│   │   ├── silver_uniones.sql
│   │   └── schema.yml
│   └── gold/
│       ├── gold_riesgo_gen.sql
│       ├── gold_pvc_evbrd.sql
│       ├── gold_reserva_cronotropica.sql
│       ├── gold_score_riesgo.sql
│       ├── gold_riesgo_enfermedad.sql
│       ├── gold_sintoma_evolucion.sql
│       └── schema.yml
├── dbt_project.yml
└── README.md

---

## Capa Bronze

Vista sobre los datos crudos sin transformar. Un único modelo `stg_bronze__resultados` que expone la tabla raw con todos los pacientes y variables del estudio.

---

## Capa Silver — Modelo estrella

Implementa un modelo estrella limpio con tres dimensiones y dos tablas de hechos.

### Dimensiones

| Modelo | Descripción |
|--------|-------------|
| `silver_pacientes` | Dimensión pura de pacientes. Atributos demográficos, clínicos y outcomes. Una fila por paciente. |
| `silver_grupos` | Catálogo de enfermedades (MCAVI, MCD, Sano) con fenotipo clínico. |
| `silver_genes` | Catálogo de genes con familia génica. Incluye fila `no_identificado` para pacientes sin mutación. |

### Tablas de hechos

| Modelo | Descripción |
|--------|-------------|
| `silver_resultados` | Exploraciones clínicas por paciente. FKs a paciente, enfermedad y gen. Métricas de holter, ECG, CMR y ergometría. |
| `silver_uniones` | Síntomas por paciente y momento clínico (onset y follow_up). Modelo incremental diseñado para absorber futuras visitas. |

### Decisiones de diseño

- Las relaciones muchos a muchos entre dimensiones se resuelven a través de las tablas de hechos, sin tablas puente adicionales.
- `gene_id` nunca es NULL — los pacientes sin mutación apuntan a la fila `no_identificado` de `silver_genes`, lo que garantiza integridad referencial completa.
- `silver_pacientes` es una dimensión pura sin FKs a otras dimensiones.

---

## Capa Gold — Marts analíticos

Seis marts orientados a casos de uso clínicos concretos.

| Mart | Caso de uso |
|------|-------------|
| `gold_riesgo_gen` | Tasas de SCD, ICD y muerte por gen. ¿Qué gen tiene peor pronóstico? |
| `gold_pvc_evbrd` | Extrasistolia segmentada en bajo/medio/alto y prevalencia de bloqueo de rama derecha. |
| `gold_reserva_cronotropica` | Reserva cronotrópica calculada y cruzada con clase NYHA. |
| `gold_score_riesgo` | Score de riesgo global 0-9 compuesto por ECG, imagen, fibrosis, arritmia e historia familiar. |
| `gold_riesgo_enfermedad` | Tasas de eventos adversos por enfermedad y fenotipo clínico. |
| `gold_sintoma_evolucion` | Síntoma de debut cruzado con outcomes a largo plazo. |

---

## Tests

El proyecto aplica tests en todas las capas:

- **Bronze**: not_null en patient_id
- **Silver**: not_null, unique, accepted_values, relationships (integridad referencial completa) y expression_is_true para rangos clínicos
- **Gold**: not_null, unique, accepted_values en columnas categóricas y expression_is_true para validar que las tasas están entre 0 y 100

---

## Requisitos

- dbt Core >= 1.5
- dbt-snowflake
- dbt-utils
- Snowflake con bases de datos DEV_BRONZE_DB, DEV_SILVER_DB y DEV_GOLD_DB creadas

---

## Ejecución

```bash
# Ejecutar todo el pipeline
dbt run

# Ejecutar por capa
dbt run --select tag:bronze
dbt run --select tag:silver
dbt run --select tag:gold

# Ejecutar tests
dbt test

# Full refresh de modelos incrementales
dbt run --select silver_uniones --full-refresh

# Compilar sin ejecutar
dbt compile
```

---

## Autor

Carla Martín Pérez