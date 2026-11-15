"""FastAPI backend serving LSTM electricity forecasts.

Run from this folder::

    .venv/Scripts/python.exe -m uvicorn main:app --reload --port 8000

Then open http://localhost:8000/docs for the interactive API.
"""

from __future__ import annotations

import datetime as dt
from functools import lru_cache
from typing import Optional

import numpy as np
import pandas as pd
from fastapi import FastAPI, HTTPException, Query
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field, field_validator

from forecaster import HourlyData, ModelBundle, forecast_consumption, load_bundle

MAX_HORIZON = 720
MAX_INTERPOLATED_GAP = 3  # hours
TOLERANCE_KW = 0.5

app = FastAPI(
    title="Smart Household Analyzer API",
    description="Backend API for electricity consumption predictions",
    version="1.1.0",
)

# Flutter web (flutter run -d chrome / web-server) runs on another localhost
# port, so the browser needs CORS. This is a local class-project API with no
# credentials, so any origin is allowed.
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["GET", "POST"],
    allow_headers=["*"],
)


@lru_cache(maxsize=1)
def get_bundle() -> ModelBundle:
    return load_bundle()


@lru_cache(maxsize=1)
def get_data() -> HourlyData:
    return HourlyData()


# ---------------------------------------------------------------------------
# Response models
# ---------------------------------------------------------------------------


class HistoryPoint(BaseModel):
    time: dt.datetime
    kw: float
    interpolated: bool = False


class ForecastPoint(BaseModel):
    time: dt.datetime
    predicted_kw: float
    actual_kw: Optional[float] = None


class Summary(BaseModel):
    hours: int
    total_kwh: float
    average_kw: float
    peak_time: dt.datetime
    peak_kw: float


class Accuracy(BaseModel):
    mae_kw: float
    rmse_kw: float
    within_0_5_kw_pct: float
    hours_compared: int
    predicted_kwh: float = Field(description="Predicted energy over the compared hours")
    actual_kwh: float = Field(description="Actual energy over the compared hours")


class ForecastResponse(BaseModel):
    date: dt.date
    horizon_hours: int
    data_split: str
    history: list[HistoryPoint]
    forecast: list[ForecastPoint]
    summary: Summary
    accuracy: Optional[Accuracy]


class PredictRequest(BaseModel):
    history: list[float] = Field(description="The last 24 hourly readings in kW, oldest first")
    last_timestamp: dt.datetime = Field(description="Timestamp of the last history reading")
    horizon_hours: int = Field(default=24, ge=1, le=MAX_HORIZON)

    @field_validator("history")
    @classmethod
    def check_history(cls, values: list[float]) -> list[float]:
        if not all(np.isfinite(v) for v in values):
            raise ValueError("history values must be finite numbers")
        if any(v < 0 for v in values):
            raise ValueError("history values must be >= 0 kW")
        return values


class PredictResponse(BaseModel):
    horizon_hours: int
    forecast: list[ForecastPoint]
    summary: Summary


# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------


def _summary(times: pd.DatetimeIndex, predictions: np.ndarray) -> Summary:
    peak = int(np.argmax(predictions))
    return Summary(
        hours=len(predictions),
        total_kwh=round(float(predictions.sum()), 4),
        average_kw=round(float(predictions.mean()), 4),
        peak_time=times[peak].to_pydatetime(),
        peak_kw=round(float(predictions[peak]), 4),
    )


def _accuracy(predicted: np.ndarray, actual: np.ndarray) -> Optional[Accuracy]:
    mask = np.isfinite(actual)
    if not mask.any():
        return None
    errors = predicted[mask] - actual[mask]
    return Accuracy(
        mae_kw=round(float(np.mean(np.abs(errors))), 4),
        rmse_kw=round(float(np.sqrt(np.mean(errors ** 2))), 4),
        within_0_5_kw_pct=round(float(np.mean(np.abs(errors) <= TOLERANCE_KW) * 100), 2),
        hours_compared=int(mask.sum()),
        predicted_kwh=round(float(predicted[mask].sum()), 4),
        actual_kwh=round(float(actual[mask].sum()), 4),
    )


def _longest_nan_run(values: np.ndarray) -> int:
    longest = run = 0
    for missing in np.isnan(values):
        run = run + 1 if missing else 0
        longest = max(longest, run)
    return longest


def _history_for(data: HourlyData, origin: int, seq_len: int):
    """The seq_len hours before ``origin``, with short gaps interpolated.

    Only past readings are used: gaps inside the window are filled linearly,
    and a gap at the very end is carried forward from the last reading.
    """
    raw = data.values[origin - seq_len:origin]
    longest = _longest_nan_run(raw)
    if longest > MAX_INTERPOLATED_GAP:
        start = data.index[origin - seq_len]
        raise HTTPException(
            status_code=422,
            detail=(
                f"The 24 hours before this date (from {start:%Y-%m-%d %H:%M}) have a "
                f"{longest}-hour gap in the dataset; only gaps of up to "
                f"{MAX_INTERPOLATED_GAP} hours can be filled. Pick another date."
            ),
        )
    # Include a little earlier context so a gap at the window start can be
    # interpolated from the hours before it.
    context_start = max(0, origin - seq_len - MAX_INTERPOLATED_GAP)
    context = data.series.iloc[context_start:origin]
    filled = context.interpolate(method="linear", limit_area="inside").ffill().bfill()
    filled = filled.to_numpy()[-seq_len:]
    if not np.isfinite(filled).all():
        raise HTTPException(status_code=422, detail="Not enough readings before this date to forecast.")
    return filled, np.isnan(raw)


@lru_cache(maxsize=256)
def _cached_forecast(origin: int, horizon: int) -> tuple:
    bundle, data = get_bundle(), get_data()
    history, interpolated = _history_for(data, origin, bundle.sequence_length)
    predictions = forecast_consumption(bundle, history, horizon, data.index[origin - 1])
    return history, interpolated, predictions


# ---------------------------------------------------------------------------
# Endpoints
# ---------------------------------------------------------------------------


@app.get("/")
def home():
    return {"message": "Smart Household Analyzer API is running"}


@app.get("/health")
def health():
    bundle, data = get_bundle(), get_data()
    seq_len = bundle.sequence_length
    first_date = (data.start + pd.Timedelta(hours=seq_len)).ceil("D").date()
    return {
        "status": "ok",
        "model": {
            **bundle.config,
            "scaler": type(bundle.scaler).__name__,
            "scaler_range_kw": [float(bundle.scaler.data_min_[0]), float(bundle.scaler.data_max_[0])],
        },
        "data": {
            "start": data.start.isoformat(),
            "end": data.end.isoformat(),
            "hours": len(data.values),
            "missing_hours": int(np.isnan(data.values).sum()),
            "splits": data.split_ranges(),
        },
        "forecast": {
            "first_date": first_date.isoformat(),
            "last_date": data.end.normalize().date().isoformat(),
            "max_horizon_hours": MAX_HORIZON,
            "max_interpolated_gap_hours": MAX_INTERPOLATED_GAP,
        },
    }


@app.get("/forecast", response_model=ForecastResponse)
def forecast(
    date: dt.date = Query(description="Forecast starts at midnight of this date (YYYY-MM-DD)"),
    horizon_hours: int = Query(default=24, ge=1, le=MAX_HORIZON),
):
    bundle, data = get_bundle(), get_data()
    seq_len = bundle.sequence_length

    start = pd.Timestamp(date)
    origin = data.position(start)
    first_date = (data.start + pd.Timedelta(hours=seq_len)).ceil("D")
    last_date = data.end.normalize()
    if start < first_date or start > last_date:
        raise HTTPException(
            status_code=422,
            detail=(
                f"date must be between {first_date:%Y-%m-%d} and {last_date:%Y-%m-%d} "
                "(the forecast needs the 24 dataset hours before it)."
            ),
        )

    history, interpolated, predictions = _cached_forecast(origin, horizon_hours)

    times = pd.date_range(start=start, periods=horizon_hours, freq="h")
    actual = np.full(horizon_hours, np.nan)
    available = data.values[origin:origin + horizon_hours]
    actual[:len(available)] = available

    history_times = data.index[origin - seq_len:origin]
    return ForecastResponse(
        date=date,
        horizon_hours=horizon_hours,
        data_split=data.split_of(origin),
        history=[
            HistoryPoint(time=t.to_pydatetime(), kw=round(float(v), 4), interpolated=bool(i))
            for t, v, i in zip(history_times, history, interpolated)
        ],
        forecast=[
            ForecastPoint(
                time=t.to_pydatetime(),
                predicted_kw=round(float(p), 4),
                actual_kw=None if np.isnan(a) else round(float(a), 4),
            )
            for t, p, a in zip(times, predictions, actual)
        ],
        summary=_summary(times, predictions),
        accuracy=_accuracy(predictions, actual),
    )


@app.post("/predict", response_model=PredictResponse)
def predict(request: PredictRequest):
    bundle = get_bundle()
    if len(request.history) != bundle.sequence_length:
        raise HTTPException(
            status_code=422,
            detail=f"history must have exactly {bundle.sequence_length} hourly values, got {len(request.history)}.",
        )
    last = pd.Timestamp(request.last_timestamp)
    if last.tzinfo is not None:
        last = last.tz_convert(None)
    last = last.floor("h")
    predictions = forecast_consumption(bundle, request.history, request.horizon_hours, last)
    times = pd.date_range(start=last + pd.Timedelta(hours=1), periods=request.horizon_hours, freq="h")
    return PredictResponse(
        horizon_hours=request.horizon_hours,
        forecast=[ForecastPoint(time=t.to_pydatetime(), predicted_kw=round(float(p), 4)) for t, p in zip(times, predictions)],
        summary=_summary(times, predictions),
    )
