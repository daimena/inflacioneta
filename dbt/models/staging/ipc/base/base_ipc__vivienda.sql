select
    indice_tiempo as fecha,
    'vivienda' as serie,
    'division' as grupo,
    ipc_vivienda_agua_electricidad_combustibles_nacional as valor
from {{ source('raw', 'ipc_vivienda') }}
