select
    indice_tiempo as fecha,
    'prendas_vestir_calzado' as serie,
    'division' as grupo,
    ipc_prendas_vestir_calzado_nacional as valor
from {{ source('raw', 'ipc_prendas_vestir_calzado') }}
