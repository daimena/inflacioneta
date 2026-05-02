select
    indice_tiempo as fecha,
    'bienes_servicios_varios' as serie,
    'division' as grupo,
    ipc_bienes_servicios_varios_nacional as valor
from {{ source('raw', 'ipc_bienes_servicios_varios') }}
