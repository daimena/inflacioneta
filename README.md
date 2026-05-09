# inflacioneta

## Instalación

Requiere Python 3. Este proyecto utilizar entornos virtuales con `venv`.

```bash
python -m venv .venv
source ./venv/bin/activate
python pip install -r requirements.txt
```

`pip` instala, entre otras cosas, `dbt`, el cual tiene sus propias dependencias. Estas se instalan con:

```bash
cd dbt
dbt deps
```

## Uso

Para crear las vistas SQL de staging, `dbt run`. Para ejecutar los tests sobre las vistas **ya creadas**, `dbt test`.

## Base de Datos

Este proyecto carga archivos crudos en formato CSV a través de DuckDB. El CLI se puede instalar con `curl https://install.duckdb.org | sh`, y acceder a la base de datos mediante:

```bash
duckdb data/data/inflacioneta.duckdb
```