select
    indice_tiempo as fecha,
    'hoteles_restaurantes' as serie,
    'division' as grupo,
    ipc_restaurantes_hoteles_nacional as valor
from {{ source('raw', 'ipc_hoteles_restaurantes') }}
