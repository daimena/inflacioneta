select
    indice_tiempo as fecha,
    'comunicaciones' as serie,
    'division' as grupo,
    ipc_comunicaciones_nacional as valor
from {{ source('raw', 'ipc_comunicaciones') }}
