select
    indice_tiempo as fecha,
    'transporte' as serie,
    'division' as grupo,
    ipc_transporte_nacional as valor
from {{ source('raw', 'ipc_transporte') }}
