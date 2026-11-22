"""Piccole funzioni di supporto per eseguire i file .sql dal notebook."""
from pathlib import Path

import duckdb
from IPython.display import Markdown, display

ROOT = Path(__file__).resolve().parents[1]
SQL_DIR = ROOT / "sql"
DB_PATH = ROOT / "data" / "olist.duckdb"


def connect():
    """Apre il database (in sola lettura) e crea le viste di base."""
    if not DB_PATH.exists():
        raise FileNotFoundError(
            "Database non trovato: esegui prima scripts/download_data.py "
            "e scripts/build_database.py"
        )
    con = duckdb.connect(str(DB_PATH))
    con.execute((SQL_DIR / "00_viste_base.sql").read_text())
    return con


def run_sql(con, filename, show_query=True):
    """Esegue un file della cartella sql/ e restituisce un DataFrame pandas.

    Se show_query=True stampa anche la query, così nel notebook si vede
    sempre quale SQL ha prodotto ogni tabella.
    """
    query = (SQL_DIR / filename).read_text()
    if show_query:
        display(Markdown(f"```sql\n{query.strip()}\n```"))
    return con.sql(query).df()
