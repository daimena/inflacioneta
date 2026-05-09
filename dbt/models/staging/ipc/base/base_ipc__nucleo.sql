select
    indice_tiempo as fecha,
    'nucleo' as serie,
    'agregado' as grupo,
    ipc_nucleo_nacional as valor
from {{ source('raw', 'ipc_nucleo') }}
