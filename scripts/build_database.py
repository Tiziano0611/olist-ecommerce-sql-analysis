"""Carica i CSV Olist in un database DuckDB (data/olist.duckdb).

Perché un database e non solo i CSV?
- le analisi si scrivono in SQL, come si farebbe in azienda su un data warehouse;
- i tipi (date, numeri) vengono fissati una volta sola, qui;
- DuckDB gira in locale, senza server, ed è velocissimo su file di questa taglia.

Uso:  python scripts/build_database.py
"""
from pathlib import Path

import duckdb
import pandas as pd

ROOT = Path(__file__).resolve().parents[1]
RAW = ROOT / "data" / "raw"
DB_PATH = ROOT / "data" / "olist.duckdb"

TABLES = {
    "orders": "olist_orders_dataset.csv",
    "order_items": "olist_order_items_dataset.csv",
    "order_payments": "olist_order_payments_dataset.csv",
    "order_reviews": "olist_order_reviews_dataset.csv",
    "customers": "olist_customers_dataset.csv",
    "sellers": "olist_sellers_dataset.csv",
    "products": "olist_products_dataset.csv",
    "category_translation": "product_category_name_translation.csv",
}

DATE_COLS = {
    "orders": ["order_purchase_timestamp", "order_approved_at",
               "order_delivered_carrier_date", "order_delivered_customer_date",
               "order_estimated_delivery_date"],
    "order_items": ["shipping_limit_date"],
    "order_reviews": ["review_creation_date", "review_answer_timestamp"],
}

# I CAP brasiliani hanno zeri iniziali: vanno letti come testo
TEXT_COLS = {"customer_zip_code_prefix": str, "seller_zip_code_prefix": str}


def load_csv(table, filename):
    df = pd.read_csv(RAW / filename, dtype=TEXT_COLS, low_memory=False)
    # Alcune copie del file recensioni hanno colonne vuote in coda: le tolgo
    df = df.loc[:, ~df.columns.str.startswith("Unnamed")]
    for col in DATE_COLS.get(table, []):
        df[col] = pd.to_datetime(df[col], errors="coerce")
    return df


def main():
    if DB_PATH.exists():
        DB_PATH.unlink()
    con = duckdb.connect(str(DB_PATH))
    for table, filename in TABLES.items():
        df = load_csv(table, filename)
        con.register("tmp_df", df)
        con.execute(f"CREATE TABLE {table} AS SELECT * FROM tmp_df")
        con.unregister("tmp_df")
        print(f"{table:<22} {len(df):>8,} righe")
    con.close()
    print(f"Database creato: {DB_PATH}")


if __name__ == "__main__":
    main()
