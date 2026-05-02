select
    indice_tiempo as fecha,
    'bebidas_alc_tabaco' as serie,
    'division' as grupo,
    ipc_bebidas_alcoholicas_tabaco_nacional as valor
from {{ source('raw', 'ipc_bebidas_alc_tabaco') }}
