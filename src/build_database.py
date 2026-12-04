"""
Build the SQLite database used by the analysis.

What this script does, step by step:
  1. Downloads three public CSV files from Our World in Data (OWID)
     (skipped if the files are already in data/raw/).
  2. Loads each CSV into its own table in data/ai_investment.db.

Run it from the project root:
    python src/build_database.py
"""

import sqlite3
import urllib.request
from pathlib import Path

import pandas as pd

ROOT = Path(__file__).resolve().parent.parent
RAW_DIR = ROOT / "data" / "raw"
DB_PATH = ROOT / "data" / "ai_investment.db"

OWID = "https://ourworldindata.org/grapher/{}.csv?v=1&csvType=full&useColumnShortNames=false"

# file name -> OWID chart id
SOURCES = {
    "stanford_ai_index.csv": "private-investment-in-artificial-intelligence",  # Quid via Stanford AI Index 2026
    "cset_country.csv": "private-investment-in-artificial-intelligence-cset",  # CSET (Georgetown)
    "population.csv": "population",                                            # UN / HYDE via OWID
}


def download_if_missing() -> None:
    RAW_DIR.mkdir(parents=True, exist_ok=True)
    for filename, chart_id in SOURCES.items():
        path = RAW_DIR / filename
        if path.exists():
            print(f"[skip] {filename} already downloaded")
            continue
        print(f"[download] {filename}")
        urllib.request.urlretrieve(OWID.format(chart_id), path)


def load_tables(con: sqlite3.Connection) -> None:
    # 1) Stanford AI Index: 4 regions (US, China, Europe, World), 2013-2025
    df = pd.read_csv(RAW_DIR / "stanford_ai_index.csv")
    df.columns = ["region", "code", "year", "investment_usd"]
    df.to_sql("stanford_investment", con, if_exists="replace", index=False)

    # 2) CSET: ~130 countries + regional totals, 2016-2025
    df = pd.read_csv(RAW_DIR / "cset_country.csv")
    df.columns = ["country", "code", "year", "investment_usd"]
    # OWID codes regions as "OWID_xxx" or leaves them empty -> flag them
    df["is_region"] = df["code"].isna() | df["code"].astype(str).str.startswith("OWID")
    df.to_sql("cset_investment", con, if_exists="replace", index=False)

    # 3) Population: keep recent years only (the file goes back to 10,000 BC!)
    df = pd.read_csv(RAW_DIR / "population.csv")
    df.columns = ["country", "code", "year", "population"]
    df = df[df["year"] >= 2010]
    df.to_sql("population", con, if_exists="replace", index=False)


def main() -> None:
    download_if_missing()
    with sqlite3.connect(DB_PATH) as con:
        load_tables(con)
        for table in ["stanford_investment", "cset_investment", "population"]:
            n = con.execute(f"SELECT COUNT(*) FROM {table}").fetchone()[0]
            print(f"[ok] {table}: {n} rows")
    print(f"Database ready: {DB_PATH.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
