SELECT fecha
from {{ ref('stg_ipc') }}
where day(fecha) <> 1