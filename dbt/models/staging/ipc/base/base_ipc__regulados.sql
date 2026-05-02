select
    indice_tiempo as fecha,
    'regulados' as serie,
    'agregado' as grupo,
    ipc_regulados_nacional as valor
from {{ source('raw', 'ipc_regulados') }}
