"""Descarga las series del IPC INDEC desde el portal datos.gob.ar.

Lee la configuración de series desde series_ids.yaml, baja cada serie como CSV,
y la guarda en data/raw/ con la fecha de descarga incluida en el nombre del archivo.
"""

import argparse
import sys
from datetime import date
from pathlib import Path

import requests
import yaml

API_BASE = "https://apis.datos.gob.ar/series/api/series"
CONFIG_PATH = Path(__file__).parent / "series_ids.yaml"
OUTPUT_DIR = Path(__file__).parent.parent / "data" / "raw"
DEFAULT_START_DATE = "2020-01-01"


def fecha_iso(s: str) -> str:
    try:
        date.fromisoformat(s)
    except ValueError:
        raise argparse.ArgumentTypeError(f"Fecha inválida: {s!r} (esperado YYYY-MM-DD)")
    return s


def cargar_series(config_path: Path) -> dict[str, str]:
    """Lee el YAML y devuelve un dict plano: slug -> serie_id."""
    config = yaml.safe_load(config_path.read_text())
    series = {} 
    for grupo in config.values():
        series.update(grupo)
    return series


def descargar_serie(serie_id: str, start_date: str) -> bytes:
    """Pega contra la API y devuelve el CSV crudo.

    Lanza requests.HTTPError si el server responde con status >= 400.
    """
    response = requests.get(
        API_BASE,
        params={
            "ids": serie_id,
            "format": "csv",
            "start_date": start_date,
            "metadata": "full",
        }
    )
    response.raise_for_status()
    return response.content


def guardar_serie(contenido: bytes, output_dir: Path, slug: str, fecha_descarga: str) -> Path:
    """Guarda el CSV en output_dir con nombre ipc_<slug>_<fecha>.csv."""
    output_dir.mkdir(parents=True, exist_ok=True)
    output_path = output_dir / f"ipc_{slug}_{fecha_descarga}.csv"
    output_path.write_bytes(contenido)
    return output_path


def main() -> None:
    parser = argparse.ArgumentParser(description="Descarga series del IPC INDEC.")
    parser.add_argument(
        "--start-date",
        type=fecha_iso,
        default=DEFAULT_START_DATE,
        help=f"Fecha inicial en formato YYYY-MM-DD (default: {DEFAULT_START_DATE})",
    )
    args = parser.parse_args()

    series = cargar_series(CONFIG_PATH)
    fecha_descarga = date.today().isoformat()

    print(f"Descargando {len(series)} series desde {args.start_date}...")

    for slug, serie_id in series.items():
        try:
            contenido = descargar_serie(serie_id, args.start_date)
            ruta = guardar_serie(contenido, OUTPUT_DIR, slug, fecha_descarga)
            print(f"  [OK]  {slug:28s} -> {ruta.name}")
        except requests.HTTPError as e:
            print(
                f"  [ERR] {slug:28s} -> HTTP {e.response.status_code}",
                file=sys.stderr,
            )
            raise


if __name__ == "__main__":
    main()
