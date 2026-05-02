select
    indice_tiempo as fecha,
    'equipamiento_hogar' as serie,
    'division' as grupo,
    ipc_equipamiento_mantenimientos_hogar_nacional as valor
from {{ source('raw', 'ipc_equipamiento_hogar') }}
