select
    indice_tiempo as fecha,
    'salud' as serie,
    'division' as grupo,
    ipc_salud_nacional as valor
from {{ source('raw', 'ipc_salud') }}
