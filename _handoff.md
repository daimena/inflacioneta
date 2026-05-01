# Session handoff — Dai's inflation analysis portfolio project

> Archivo temporal para retomar esta conversación en otra sesión de Claude. Borrar cuando ya no sea necesario.

## A quién estás ayudando

Estás trabajando con **Dai** (Daiana Mena), Data Engineer en Quales Group en Buenos Aires (marzo 2024 – presente, promovida desde Data Developer en mayo 2025). Está construyendo este proyecto como pieza de portfolio para cambiar de trabajo.

## Por qué existe este proyecto

Dai apunta a roles de **Analytics Engineer** en equipos con buenas prácticas de ingeniería (testing, code review, version control, stack moderno de datos). Su trabajo actual es PowerBI/SQL/Azure Data Factory — sólida en modelado de datos y lógica de negocio, pero sin exposición a git workflows, testing, dbt, etc. Este proyecto es el artefacto de portfolio que va a demostrar esas prácticas.

Es autoconsciente por no tener formación formal en CS (vino de enfermería → bootcamp Henry → carrera en datos). El proyecto debe ser modesto en alcance pero ejecutado prolijamente. **Calidad > ambición.**

## Cómo quiere trabajar

- Quiere escribir el código ella, aprender en el camino. Usar AI como **acelerador** (explicar conceptos, sugerir patrones, revisar código) **no como sustituto** (no generar código top-to-bottom para que copie sin entender).
- Está repasando Python — asumir conocimientos básicos pero explicar idioms y convenciones modernas cuando aparezcan.
- **Comunicación en español.**

## El proyecto: "inflacioneta"

Repo en `/home/nventuro/inflacioneta`. Ya conectado a GitHub.

**Pregunta que responde:** ¿Cómo evolucionó el costo real (ajustado por dólar) de cada categoría de bienes/servicios entre 2020 y 2026?

**El framing honesto:** Los datos del IPC son *índices* (base diciembre 2016 = 100), no precios absolutos. Por eso la métrica es "costo relativo en USD respecto a una fecha base" (enero 2020), no "cuántos dólares cuesta un corte de pelo."

## Decisiones de diseño ya tomadas

- **Título objetivo:** Analytics Engineer (mid-level, no junior).
- **Stack técnico:** dbt-duckdb + Python + pytest + GitHub Actions.
- **Rango temporal:** 2020-01-01 → presente (último dato disponible: marzo 2026).
- **Fecha base de normalización:** enero 2020 (todo indexado a 100 en ese punto).
- **Granularidad IPC:** 12 divisiones COICOP + 4 agregados analíticos. Sin sub-categorías.
- **Cotización del dólar:** tres en paralelo (oficial, blue, MEP) para que el chart final muestre la diferencia.
- **DROPPED el corte bienes vs servicios** — no está disponible como time series en datos.gob.ar. Solo hay divisiones y agregados de alto nivel. Usando solo divisiones para V1.
- **Clasificación INDEC se usa tal cual** — no recategorizar manualmente.

## Modelo dimensional planeado

```
dim_categoria
─────────────
categoria_id (PK)
codigo_indec
nombre
division_indec
nivel_general (bool)

dim_fecha
─────────
fecha_id (PK)
fecha
año, mes, trimestre
es_fecha_base (bool)   -- marca enero 2020

fct_costo_real_mensual
──────────────────────
fecha_id (FK)
categoria_id (FK)
indice_ipc
indice_ipc_normalizado_ene2020
cotizacion_dolar_oficial
cotizacion_dolar_blue
cotizacion_dolar_mep
costo_relativo_usd_oficial
costo_relativo_usd_blue
costo_relativo_usd_mep
```

Grain: (categoría, mes). ~16 categorías × 6 años × 12 meses ≈ 1200 filas.

## Patrón arquitectónico

- Scripts en `ingestion/` bajan de las APIs y cachean a `data/raw/<source>_<slug>_<fecha>.csv`.
- dbt lee de `data/raw/`, **NO** de las APIs (separación E de T+L).
- Los CSVs en `data/raw/` van al repo (chicos, públicos).
- Filenames incluyen fecha de descarga para trazabilidad.

## Estado del proyecto al 2026-05-01

### Hecho

- Repo creado en `/home/nventuro/inflacioneta`, conectado a GitHub.
- **`ingestion/series_ids.yaml`** — tiene los 16 IDs de series IPC INDEC (nacional, mensual, activos):
  - 4 agregados con prefix `148.3_`: nivel_general, nucleo, estacionales, regulados
  - 12 divisiones con prefix `146.3_`: alimentos_bebidas_no_alc, bebidas_alc_tabaco, prendas_vestir_calzado, vivienda, equipamiento_hogar, salud, transporte, comunicaciones, recreacion_cultura, educacion, hoteles_restaurantes, bienes_servicios_varios
- **`ingestion/fetch_ipc.py`** — script Python que lee el YAML, descarga cada serie como CSV, guarda en `data/raw/ipc_<slug>_<YYYY-MM-DD>.csv`. Usa `requests`, `yaml`, `pathlib`, `argparse`. Type-hinted, tiene docstrings, lanza excepción en errores HTTP. **TODAVÍA NO PROBADO/CORRIDO.**

### Próximos pasos (en orden)

1. Instalar deps: `pip install requests pyyaml` (sin `requirements.txt` ni `pyproject.toml` todavía — se podría crear).
2. **Correr el script** y verificar que aparecen los CSVs en `data/raw/`.
3. Inspeccionar los CSVs descargados (columnas, formato de fecha, manejo de nulls).
4. Escribir `ingestion/fetch_dolar.py` para dolarapi.com — tres cotizaciones.
5. Tests de pytest para los dos fetchers (test_yaml_loading, test_filename_format, mock HTTP errors).
6. Inicializar dbt con adaptador DuckDB.
7. Modelos staging (uno por CSV fuente).
8. Modelo intermediate (join IPC + FX, normalización, costos USD).
9. Modelos marts (dim_categoria, dim_fecha, fct_costo_real_mensual).
10. Data tests en dbt (unique, not_null, accepted_values, custom range checks).
11. CI con GitHub Actions: deps + fetchers + dbt build + pytest.
12. Notebook de análisis (`analysis/exploration.ipynb`) con el chart final.
13. README explicando: pregunta, fuentes, decisiones, cómo correr, resultado.

## Notas técnicas importantes

### API del INDEC

- Base URL: `https://apis.datos.gob.ar/series/api/series`
- Params útiles: `ids=<csv>`, `format=csv|json`, `start_date=YYYY-MM-DD`, `metadata=full`
- Las series siguen patrón codificado. Divisiones con prefix `146.3_`, agregados con `148.3_`.
- Frecuencia mensual = `R/P1M`.
- Search endpoint: `https://apis.datos.gob.ar/series/api/search?q=<query>&limit=N` — para encontrar más series si hace falta.

### Cosas que NO funcionaron (no perder tiempo)

- El catálogo visual `datosgobar.github.io/series-tiempo-ar-call-out/` — muerto.
- Buscar solo `q=IPC` solo devuelve los 4 agregados, no las divisiones. Para divisiones, buscar por nombre (alimentos, salud, etc.) y filtrar por prefix `146.3_`.
- El dataset "IPC apertura por categorías" es engañoso — "categorías" ahí son los 4 cortes analíticos, NO las 12 divisiones COICOP.
- Paginación de la search API capea ~100 resultados únicos — no confiar en el campo `count` para browsing.

### dolarapi.com (próximo, todavía no implementado)

- Gratis, sin auth.
- Endpoints tipo `https://dolarapi.com/v1/dolares/oficial`, `/blue`, `/mep`.
- Devuelve JSON.
- **Pendiente investigar**: el endpoint live devuelve valor actual; hay que ver cómo acceder a series históricas (probablemente otra ruta).

## Contexto adicional

Esta sesión arrancó con nventuro (amigo de Dai) actualizándole el CV. Eso derivó en discusión sobre objetivos de carrera (roles AE, equipos con prácticas de ingeniería, interés en ML), y de ahí en la recomendación de armar este side project. Dai tomó el control de la conversación directamente desde "hola! soy Dai".

Hay un draft del CV actualizado en `/home/nventuro/resume_draft.md` (no tocar a menos que lo pida).

**Memoria del usuario:** nventuro prefiere drafts en archivos separados, no sobrescribir originales (ver `~/.claude/projects/-home-nventuro/memory/feedback_drafts_separate_file.md`).

## Qué hacer cuando cargues este archivo

1. Leer este archivo entero.
2. Confirmar con Dai dónde quiere retomar — probablemente "corramos `fetch_ipc.py` a ver si anda" porque es el próximo paso inmediato.
3. **Continuar en español.**
4. Mantener el modo enseñanza — quiere aprender, no que le hagas las cosas.
