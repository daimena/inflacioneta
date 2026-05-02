select
    indice_tiempo as fecha,
    'nivel_general' as serie,
    'agregado' as grupo,
    ipc_nivel_general_nacional as valor
from {{ source('raw', 'ipc_nivel_general') }}
