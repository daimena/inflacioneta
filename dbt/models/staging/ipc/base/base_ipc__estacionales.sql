select
    indice_tiempo as fecha,
    'estacionales' as serie,
    'agregado' as grupo,
    ipc_estacionales_nacional as valor
from {{ source('raw', 'ipc_estacionales') }}
