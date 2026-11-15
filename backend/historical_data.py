
from pathlib import Path
from datetime import date, datetime, timedelta

import numpy as np
import pandas as pd


# Location of the exported historical dataset
BASE_DIR = Path(__file__).resolve().parent
DATA_PATH = BASE_DIR / "models" / "hourly_consumption.csv"

MEASUREMENT_COLUMNS = [
    "Global_active_power",
    "Sub_metering_1",
    "Sub_metering_2",
    "Sub_metering_3",
]


def load_historical_data():
    if not DATA_PATH.exists():
        raise FileNotFoundError(
            f"Historical dataset not found: {DATA_PATH}"
        )

    data = pd.read_csv(
        DATA_PATH,
        parse_dates=["Datetime"],
    )

    missing_columns = [
        col for col in MEASUREMENT_COLUMNS
        if col not in data.columns
    ]

    if missing_columns:
        raise ValueError(
            f"Missing dataset columns: {missing_columns}"
        )

    for column in MEASUREMENT_COLUMNS:
        data[column] = pd.to_numeric(
            data[column],
            errors="coerce",
        )

    data = data.set_index("Datetime").sort_index()

    if data.index.has_duplicates:
        raise ValueError(
            "Historical dataset contains duplicate timestamps."
        )

    return data


# Load the CSV once when FastAPI starts.
historical_data = load_historical_data()


def get_daily_summary(selected_date: date):
    # Get the 24 hourly rows for the selected date.
    day_start = pd.Timestamp(selected_date)
    day_end = day_start + pd.Timedelta(days=1)

    day_data = historical_data.loc[
        (historical_data.index >= day_start)
        & (historical_data.index < day_end)
    ].copy()

    if day_data.empty:
        raise ValueError(
            "No historical data exists for this date."
        )

    # Only use hours with valid power measurements.
    valid_data = day_data.dropna(
        subset=["Global_active_power"]
    )

    if valid_data.empty:
        raise ValueError(
            "No reliable electricity readings for this date."
        )

    # Each hourly mean power reading (kW) corresponds
    # to kWh consumed over that one-hour interval.
    total_kwh = float(
        valid_data["Global_active_power"].sum()
    )

    average_kw = float(
        valid_data["Global_active_power"].mean()
    )

    peak_kw = float(
        valid_data["Global_active_power"].max()
    )

    # UCI sub-metering is in Wh for each minute.
    # An hourly average multiplied by 60 estimates
    # the Wh consumed during that hour.
    # Exclude any hour missing a sub-meter reading.
    submeter_data = valid_data.dropna(
        subset=[
            "Sub_metering_1",
            "Sub_metering_2",
            "Sub_metering_3",
        ]
    )

    submeter_totals = {
        column: float(
            submeter_data[column].sum() * 60 / 1000
        )
        for column in [
            "Sub_metering_1",
            "Sub_metering_2",
            "Sub_metering_3",
        ]
    }

    kitchen_kwh = submeter_totals["Sub_metering_1"]
    laundry_kwh = submeter_totals["Sub_metering_2"]
    heating_ac_kwh = submeter_totals["Sub_metering_3"]

    # The category breakdown is complete only if
    # every valid power hour has sub-meter readings.
    breakdown_complete = (
        len(submeter_data) == len(valid_data)
    )

    measured_submeter_kwh = (
        kitchen_kwh + laundry_kwh + heating_ac_kwh
    )

    other_kwh = (
        max(0.0, total_kwh - measured_submeter_kwh)
        if breakdown_complete
        else None
    )

    categories = {
        "Kitchen": kitchen_kwh,
        "Laundry & Utility": laundry_kwh,
        "Water Heating & AC": heating_ac_kwh,
    }

    if other_kwh is not None:
        categories["Other / Unmetered"] = other_kwh

    highest_category = (
        max(categories, key=categories.get)
        if breakdown_complete
        else None
    )

    hourly_usage = []

    for timestamp, row in day_data.iterrows():
        power = row["Global_active_power"]

        hourly_usage.append({
            "timestamp": timestamp.isoformat(),
            "power_kw": (
                float(power)
                if pd.notna(power)
                else None
            ),
        })

    return {
        "date": selected_date.isoformat(),
        "total_energy_kwh": total_kwh,
        "average_power_kw": average_kw,
        "peak_power_kw": peak_kw,
        "valid_hours": len(valid_data),
        "expected_hours": 24,
        "is_complete": len(valid_data) == 24,
        "breakdown_complete": breakdown_complete,
        "highest_category": highest_category,
        "categories_kwh": categories,
        "hourly_usage": hourly_usage,
    }


def get_prediction_history(selected_date: date):
    # Forecast begins immediately after the selected day.
    # We need all 24 hours of that day as LSTM input.
    start = pd.Timestamp(selected_date)
    timestamps = pd.date_range(
        start=start,
        periods=24,
        freq="h",
    )

    power = historical_data[
        "Global_active_power"
    ].reindex(timestamps)

    if power.isna().any():
        raise ValueError(
            "This date does not contain 24 consecutive "
            "valid hourly electricity readings."
        )

    return {
        "date": selected_date.isoformat(),
        "history": power.astype(float).tolist(),
        "last_timestamp": timestamps[-1].isoformat(),
    }


def get_daily_history(start_date: date, end_date: date):
    if end_date < start_date:
        raise ValueError(
            "End date cannot be before start date."
        )

    if (end_date - start_date).days > 365:
        raise ValueError(
            "Choose a range of up to 366 days."
        )

    results = []
    current_date = start_date

    while current_date <= end_date:
        try:
            summary = get_daily_summary(current_date)
            results.append({
                "date": summary["date"],
                "total_energy_kwh": summary[
                    "total_energy_kwh"
                ],
                "valid_hours": summary["valid_hours"],
                "is_complete": summary["is_complete"],
            })
        except ValueError:
            results.append({
                "date": current_date.isoformat(),
                "total_energy_kwh": None,
                "valid_hours": 0,
                "is_complete": False,
            })

        current_date += timedelta(days=1)

    return {"days": results}
