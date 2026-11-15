"""Build the hourly dataset the backend serves from the raw UCI file.

Reproduces the preprocessing in ``energy_prediction.ipynb`` (cells 1, 4-6):

1. read the ``;``-separated file with ``?`` as missing,
2. combine Date (dd/mm/yyyy) and Time into a timestamp and sort,
3. resample ``Global_active_power`` to hourly means,
4. set hours with fewer than 45 valid minute readings to NaN.

Usage::

    .venv/Scripts/python.exe prepare_data.py path/to/household_power_consumption.txt

The raw file (133 MB) is not in the repo; the output CSV is.
"""

import argparse
from pathlib import Path

import numpy as np
import pandas as pd

BASE_DIR = Path(__file__).resolve().parent
DEFAULT_OUTPUT = BASE_DIR / "data" / "hourly_power.csv"

MINIMUM_READINGS = 45


def build_hourly(raw_path: Path) -> pd.DataFrame:
    df = pd.read_csv(
        raw_path,
        sep=";",
        na_values=["?"],
        low_memory=False,
        usecols=["Date", "Time", "Global_active_power"],
    )
    df["Global_active_power"] = pd.to_numeric(
        df["Global_active_power"], errors="coerce"
    )
    df["Datetime"] = pd.to_datetime(
        df["Date"] + " " + df["Time"], format="%d/%m/%Y %H:%M:%S"
    )
    df = df.sort_values("Datetime").reset_index(drop=True)

    energy = df[["Datetime", "Global_active_power"]].set_index("Datetime")
    hourly = energy.resample("h").mean()
    counts = energy.resample("h").count()["Global_active_power"]
    hourly.loc[counts < MINIMUM_READINGS, "Global_active_power"] = np.nan
    hourly.index.name = "Datetime"
    return hourly


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("raw_path", type=Path, help="household_power_consumption.txt")
    parser.add_argument("--output", type=Path, default=DEFAULT_OUTPUT)
    args = parser.parse_args()

    hourly = build_hourly(args.raw_path)
    args.output.parent.mkdir(parents=True, exist_ok=True)
    hourly.to_csv(args.output, float_format="%.6f", date_format="%Y-%m-%d %H:%M:%S")

    missing = int(hourly["Global_active_power"].isna().sum())
    print(f"Wrote {len(hourly)} hourly rows to {args.output}")
    print(f"Range: {hourly.index[0]} to {hourly.index[-1]}")
    print(f"Missing or unreliable hours: {missing}")


if __name__ == "__main__":
    main()
