with unioned as (
    select * from {{ ref('base_ipc__nivel_general') }}
    union all
    select * from {{ ref('base_ipc__nucleo') }}
    union all
    select * from {{ ref('base_ipc__estacionales') }}
    union all
    select * from {{ ref('base_ipc__regulados') }}
    union all
    select * from {{ ref('base_ipc__alimentos_bebidas_no_alc') }}
    union all
    select * from {{ ref('base_ipc__bebidas_alc_tabaco') }}
    union all
    select * from {{ ref('base_ipc__prendas_vestir_calzado') }}
    union all
    select * from {{ ref('base_ipc__vivienda') }}
    union all
    select * from {{ ref('base_ipc__equipamiento_hogar') }}
    union all
    select * from {{ ref('base_ipc__salud') }}
    union all
    select * from {{ ref('base_ipc__transporte') }}
    union all
    select * from {{ ref('base_ipc__comunicaciones') }}
    union all
    select * from {{ ref('base_ipc__recreacion_cultura') }}
    union all
    select * from {{ ref('base_ipc__educacion') }}
    union all
    select * from {{ ref('base_ipc__hoteles_restaurantes') }}
    union all
    select * from {{ ref('base_ipc__bienes_servicios_varios') }}
)

select * from unioned
