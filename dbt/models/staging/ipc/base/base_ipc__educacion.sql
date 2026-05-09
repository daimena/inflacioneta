select
    indice_tiempo as fecha,
    'educacion' as serie,
    'division' as grupo,
    ipc_educacion_nacional as valor
from {{ source('raw', 'ipc_educacion') }}
