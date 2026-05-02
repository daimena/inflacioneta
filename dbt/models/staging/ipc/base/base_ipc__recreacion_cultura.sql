select
    indice_tiempo as fecha,
    'recreacion_cultura' as serie,
    'division' as grupo,
    ipc_recreacion_cultura_nacional as valor
from {{ source('raw', 'ipc_recreacion_cultura') }}
