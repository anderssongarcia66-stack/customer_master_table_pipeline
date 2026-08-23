Welcome to your new dbt project!

### Using the starter project

Try running the following commands:
- dbt run
- dbt test


# Customer Data DBT

Proyecto desarrollado con **dbt (Data Build Tool)** para transformar información proveniente de la base de datos **Northwind**.

La lógica del proyecto está organizada por capas para separar claramente las diferentes etapas del procesamiento de datos:

```text
SOURCE
   ↓
STAGING
   ↓
INTERMEDIATE
   ├── CLEAN
   └── TRANSFORM
   ↓
RESULTS
   ↓
TABLA MAESTRA
```

---

# Models

La carpeta `models` contiene la lógica principal de transformación de datos del proyecto.

Los modelos están organizados en diferentes capas para facilitar la comprensión, mantenimiento y escalabilidad del proyecto.

## Estructura

```text
models/
│
├── 01_staging/
│   ├── 01_source.yml
│   ├── 02_schema.yml
│   ├── stg_customer.sql
│   ├── stg_employee_privileges.sql
│   └── stg_employees.sql
│
├── 02_intermediate/
│   │
│   ├── clean/
│   │   ├── 02_schema.yml
│   │   ├── clean_customer.sql
│   │   ├── clean_employee_privileges.sql
│   │   └── clean_employees.sql
│   │
│   └── transform/
│       └── tra_customer_employees.sql
│
└── 03_results/
    ├── 02_schema.yml
    └── mts_customer_employees.sql
```

El flujo general de los modelos es:

```text
SOURCE
   ↓
01_staging
   ↓
02_intermediate / clean
   ↓
02_intermediate / transform
   ↓
03_results
```

---

## 01_staging

La capa `staging` representa el primer nivel de transformación dentro de dbt.

Su función principal es obtener los datos directamente desde las tablas originales de **Northwind** y prepararlos para las siguientes etapas del procesamiento.

```text
01_staging/
├── 01_source.yml
├── 02_schema.yml
├── stg_customer.sql
├── stg_employee_privileges.sql
└── stg_employees.sql
```

### 01_source.yml

El archivo `01_source.yml` contiene la definición de las tablas fuente utilizadas por dbt mediante la función `source()`.

La fuente utilizada corresponde a:

```text
Database: Northwind
Schema:   dl_northwind
```

Ejemplos de referencias utilizadas:

```sql
{{ source('db_northwind', 'customers') }}
{{ source('db_northwind', 'employees') }}
{{ source('db_northwind', 'employee_privileges') }}
```

Los modelos de staging actualmente utilizados son:

| Modelo dbt | Tabla fuente |
|---|---|
| `stg_customer` | `customers` |
| `stg_employees` | `employees` |
| `stg_employee_privileges` | `employee_privileges` |

Estos modelos funcionan como punto de entrada de los datos al flujo de transformación.

Además, se agregan campos relacionados con la fecha de procesamiento:

```text
ingestion_year
ingestion_month
ingestion_day
```

Estos campos permiten identificar la fecha en la que los registros fueron procesados.

---

## 02_intermediate

La capa `intermediate` contiene los modelos utilizados entre la etapa de `staging` y la generación del resultado final.

Está dividida en dos subcapas:

```text
02_intermediate/
├── clean/
└── transform/
```

Esta separación permite diferenciar la limpieza de los datos de las transformaciones que combinan información proveniente de diferentes modelos.

---

## Clean

La carpeta:

```text
02_intermediate/clean/
```

contiene los modelos encargados de preparar y limpiar los datos provenientes de la capa `staging`.

Actualmente contiene:

```text
clean_customer.sql
clean_employees.sql
clean_employee_privileges.sql
```

La relación entre los modelos es:

```text
stg_customer
      ↓
clean_customer
```

```text
stg_employees
      ↓
clean_employees
```

```text
stg_employee_privileges
      ↓
clean_employee_privileges
```

Los modelos `clean` permiten trabajar con información previamente procesada antes de realizar transformaciones o combinaciones más complejas.

---

## Transform

La carpeta:

```text
02_intermediate/transform/
```

contiene los modelos encargados de combinar información proveniente de los modelos previamente preparados en la capa `clean`.

Actualmente contiene:

```text
tra_customer_employees.sql
```

El modelo utiliza:

```sql
{{ ref('clean_employees') }}
```

y:

```sql
{{ ref('clean_employee_privileges') }}
```

para relacionar la información de empleados con sus respectivos privilegios.

La relación principal se realiza mediante:

```sql
employees.id = privileges.employee_id
```

utilizando un:

```sql
LEFT JOIN
```

El flujo correspondiente es:

```text
clean_employees
        │
        │
        ├───────────────┐
        │               │
        ↓               ↓
clean_employee_privileges
        │
        └───────┬───────┘
                ↓
tra_customer_employees
```

El modelo está materializado como una tabla:

```sql
{{ config(materialized='table') }}
```

y posteriormente es utilizado como fuente para construir la tabla maestra del proyecto.

---

# 03_results

La carpeta:

```text
03_results/
```

contiene los modelos finales generados después de completar todas las transformaciones.

Actualmente contiene:

```text
mts_customer_employees.sql
```

El modelo final obtiene los datos desde:

```sql
{{ ref('tra_customer_employees') }}
```

por lo que la dependencia final es:

```text
clean_employees
        │
        ├── clean_employee_privileges
        │
        ↓
tra_customer_employees
        ↓
mts_customer_employees
```

---

## Tabla maestra

La tabla:

```text
mts_customer_employees
```

representa el resultado final del procesamiento y es la tabla que debe permanecer disponible después de finalizar la ejecución del proyecto.

El modelo está configurado como:

```sql
{{ config(
    materialized = 'incremental',
    unique_key = 'employee_id'
) }}
```

La clave utilizada para identificar registros es:

```text
employee_id
```

Al utilizar una materialización `incremental`, dbt puede agregar nuevos registros sin necesidad de reconstruir completamente la tabla en cada ejecución.

---

# Macros

La carpeta `macros` contiene lógica reutilizable que puede ser utilizada desde los diferentes modelos del proyecto.

La estructura actual es:

```text
macros/
└── cleanup.sql
```

---

## cleanup.sql

El archivo:

```text
macros/cleanup.sql
```

contiene la macro:

```text
cleanup_database()
```

Su objetivo es eliminar las tablas utilizadas únicamente durante las etapas de procesamiento después de que la tabla maestra haya sido creada correctamente.

La macro utilizada es:

```sql
{% macro cleanup_database() %}

    {{ log("Preparando cleanup de tablas staging e intermediate...", info=True) }}

    {{ return([
        "DROP TABLE IF EXISTS proceso_northwind.dl_northwind.stg_customer",
        "DROP TABLE IF EXISTS proceso_northwind.dl_northwind.stg_employees",
        "DROP TABLE IF EXISTS proceso_northwind.dl_northwind.stg_employee_privileges",

        "DROP TABLE IF EXISTS proceso_northwind.dl_northwind.clean_customer",
        "DROP TABLE IF EXISTS proceso_northwind.dl_northwind.clean_employees",
        "DROP TABLE IF EXISTS proceso_northwind.dl_northwind.clean_employee_privileges",

        "DROP TABLE IF EXISTS proceso_northwind.dl_northwind.tra_customer_employees"
    ]) }}

{% endmacro %}
```

La macro elimina las siguientes tablas:

### Staging

```text
stg_customer
stg_employees
stg_employee_privileges
```

### Intermediate - Clean

```text
clean_customer
clean_employees
clean_employee_privileges
```

### Intermediate - Transform

```text
tra_customer_employees
```

La tabla final:

```text
mts_customer_employees
```

no forma parte del proceso de eliminación.

Las tablas originales de **Northwind** definidas mediante `source()` tampoco son eliminadas.

---

# Ejecución de cleanup_database

Las macros almacenadas dentro de la carpeta `macros` no se ejecutan automáticamente.

Para ejecutar `cleanup_database()` después de construir la tabla maestra, se utiliza un `post_hook` dentro del modelo:

```text
mts_customer_employees.sql
```

Ejemplo:

```sql
{{ config(
    materialized = 'incremental',
    unique_key = 'employee_id',
    post_hook = cleanup_database()
) }}
```

El `post_hook` indica a dbt que debe ejecutar la macro después de completar correctamente la construcción del modelo final.

El flujo queda de la siguiente manera:

```text
STAGING
   │
   ├── stg_customer
   ├── stg_employees
   └── stg_employee_privileges
   │
   ↓
CLEAN
   │
   ├── clean_customer
   ├── clean_employees
   └── clean_employee_privileges
   │
   ↓
TRANSFORM
   │
   └── tra_customer_employees
   │
   ↓
RESULTS
   │
   └── mts_customer_employees
   │
   ↓
POST-HOOK
   │
   └── cleanup_database()
```

---

# Resultado final

Antes de ejecutar el `post_hook`, la base de datos puede contener:

```text
proceso_northwind
└── dl_northwind
    ├── stg_customer
    ├── stg_employees
    ├── stg_employee_privileges
    ├── clean_customer
    ├── clean_employees
    ├── clean_employee_privileges
    ├── tra_customer_employees
    └── mts_customer_employees
```

Después de ejecutar:

```text
cleanup_database()
```

las tablas auxiliares utilizadas durante el procesamiento son eliminadas.

El resultado esperado es:

```text
proceso_northwind
└── dl_northwind
    └── mts_customer_employees
```

De esta manera, solamente se mantiene la tabla maestra con la información final del proceso.

---

# Flujo completo del proyecto

```text
Northwind
   │
   │
   │ source()
   ↓
01_STAGING
   │
   ├── stg_customer
   ├── stg_employees
   └── stg_employee_privileges
   │
   ↓
02_INTERMEDIATE
   │
   ├── CLEAN
   │     ├── clean_customer
   │     ├── clean_employees
   │     └── clean_employee_privileges
   │
   ↓
   TRANSFORM
   │
   └── tra_customer_employees
   │
   ↓
03_RESULTS
   │
   └── mts_customer_employees
   │
   ↓
POST-HOOK
   │
   └── cleanup_database()
   │
   ↓
RESULTADO FINAL
   │
   └── mts_customer_employees
```

Esta arquitectura permite mantener separadas las diferentes etapas del procesamiento de datos, facilitando la comprensión del proyecto y evitando conservar tablas auxiliares después de haber generado correctamente la tabla maestra.