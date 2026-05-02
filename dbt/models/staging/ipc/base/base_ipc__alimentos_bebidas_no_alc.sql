select
    indice_tiempo as fecha,
    'alimentos_bebidas_no_alc' as serie,
    'division' as grupo,
    ipc_alimentos_bebidas_no_alcoholicas_nacional as valor
from {{ source('raw', 'ipc_alimentos_bebidas_no_alc') }}
