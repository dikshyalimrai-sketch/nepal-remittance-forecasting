"""Load the cleaned monthly dataset (CSV) into MySQL.

Reads DATA_FILE, empties monthly_data and reloads it (same idea as the ETL
"truncate and reload" step). Runs once when the stack starts.
"""
import os
import sys

import pandas as pd
from sqlalchemy import create_engine, text

COLUMNS = [
    "date", "fiscal_year", "month_name", "remittance_npr_million",
    "usd_npr_rate_nrb", "forex_reserves_usd_million", "new_workers", "renew_workers",
]


def main() -> int:
    path = os.environ.get("DATA_FILE", "/data/monthly_merged_v3.csv")
    df = pd.read_csv(path, parse_dates=["date"])
    missing = [c for c in COLUMNS if c not in df.columns]
    if missing:
        print(f"ERROR: columns missing in {path}: {missing}")
        return 1
    df = df[COLUMNS].sort_values("date")
    if df["date"].duplicated().any():
        print("ERROR: duplicate dates in the CSV")
        return 1

    url = "mysql+pymysql://{u}:{p}@{h}:{port}/{d}".format(
        u=os.environ["DB_USERNAME"], p=os.environ["DB_PASSWORD"],
        h=os.environ["DB_HOST"], port=os.environ.get("DB_PORT", "3306"),
        d=os.environ["DB_DATABASE"],
    )
    engine = create_engine(url)
    with engine.begin() as conn:
        conn.execute(text("DELETE FROM monthly_data"))
        df.to_sql("monthly_data", conn, if_exists="append", index=False)
        n = conn.execute(text("SELECT COUNT(*) FROM monthly_data")).scalar()
    print(f"Loaded {n} rows into monthly_data "
          f"({df['date'].min():%Y-%m-%d} to {df['date'].max():%Y-%m-%d}).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
