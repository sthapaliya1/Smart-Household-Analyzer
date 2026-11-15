"""Model loading, hourly data and recursive forecasting for the LSTM.

The forecasting logic mirrors ``forecast_consumption`` in
``energy_prediction.ipynb`` (cell 27) so the API returns the same numbers the
notebook does:

* the input window is 24 rows of
  ``[scaled power, hour sin, hour cos, day-of-week sin, day-of-week cos]``,
* each step predicts the next hour, clamps it to >= 0 kW, appends it with the
  next timestamp's time features and slides the window.
"""

from __future__ import annotations

from dataclasses import dataclass
from pathlib import Path

import joblib
import numpy as np
import pandas as pd
import torch

from model import LSTMModel

BASE_DIR = Path(__file__).resolve().parent
MODEL_PATH = BASE_DIR / "models" / "lstm_model_cyclical.pth"
SCALER_PATH = BASE_DIR / "models" / "scaler_cyclical.pkl"
DATA_PATH = BASE_DIR / "data" / "hourly_power.csv"

TARGET = "Global_active_power"
TRAIN_RATIO = 0.70
VAL_RATIO = 0.15


@dataclass
class ModelBundle:
    model: LSTMModel
    scaler: object
    config: dict

    @property
    def sequence_length(self) -> int:
        return int(self.config["sequence_length"])

    # MinMaxScaler is linear: scaled = x * scale_ + min_. Applying it directly
    # gives the same values as scaler.transform without the per-call
    # DataFrame overhead (the notebook calls transform twice per step).
    def scale(self, kw):
        return np.asarray(kw, dtype=np.float64) * self.scaler.scale_[0] + self.scaler.min_[0]

    def unscale(self, scaled):
        return (np.asarray(scaled, dtype=np.float64) - self.scaler.min_[0]) / self.scaler.scale_[0]


def load_bundle(model_path: Path = MODEL_PATH, scaler_path: Path = SCALER_PATH) -> ModelBundle:
    """Build the LSTM from the checkpoint's own config and load its weights."""
    if not model_path.is_file():
        raise FileNotFoundError(f"Model not found: {model_path}")
    if not scaler_path.is_file():
        raise FileNotFoundError(f"Scaler not found: {scaler_path}")

    checkpoint = torch.load(model_path, map_location="cpu", weights_only=True)
    if not isinstance(checkpoint, dict) or "model_state_dict" not in checkpoint:
        raise ValueError("Checkpoint must be a dict with 'model_state_dict' and its config")

    config = {k: v for k, v in checkpoint.items() if k != "model_state_dict"}
    for key in ("input_size", "hidden_size", "num_layers", "output_size", "sequence_length"):
        if key not in config:
            raise ValueError(f"Checkpoint config is missing '{key}'")

    model = LSTMModel(
        input_size=int(config["input_size"]),
        hidden_size=int(config["hidden_size"]),
        num_layers=int(config["num_layers"]),
        output_size=int(config["output_size"]),
    )
    model.load_state_dict(checkpoint["model_state_dict"])
    model.eval()

    scaler = joblib.load(scaler_path)
    return ModelBundle(model=model, scaler=scaler, config=config)


def time_features(timestamps) -> np.ndarray:
    """Cyclical hour-of-day and day-of-week features, shape (n, 4)."""
    ts = pd.DatetimeIndex(timestamps)
    hour = np.asarray(ts.hour, dtype=np.float64)
    day = np.asarray(ts.day_of_week, dtype=np.float64)
    return np.column_stack([
        np.sin(2 * np.pi * hour / 24),
        np.cos(2 * np.pi * hour / 24),
        np.sin(2 * np.pi * day / 7),
        np.cos(2 * np.pi * day / 7),
    ])


def build_window(bundle: ModelBundle, history_kw, last_timestamp) -> np.ndarray:
    """The (sequence_length, 5) float32 model input for a history ending at last_timestamp."""
    history_times = pd.date_range(end=pd.Timestamp(last_timestamp), periods=len(history_kw), freq="h")
    return np.column_stack([bundle.scale(history_kw), time_features(history_times)]).astype(np.float32)


def forecast_consumption(bundle: ModelBundle, history, horizon: int, last_timestamp) -> np.ndarray:
    """Recursive forecast of ``horizon`` hourly kW values after ``last_timestamp``."""
    history = np.asarray(history, dtype=np.float32).reshape(-1)
    seq_len = bundle.sequence_length
    if len(history) != seq_len:
        raise ValueError(f"Expected {seq_len} hourly readings, got {len(history)}.")
    if not np.isfinite(history).all():
        raise ValueError("History contains invalid values.")
    if horizon < 1:
        raise ValueError("Horizon must be positive.")

    last_timestamp = pd.Timestamp(last_timestamp)
    window = build_window(bundle, history, last_timestamp)
    future_times = pd.date_range(start=last_timestamp + pd.Timedelta(hours=1), periods=horizon, freq="h")
    future_features = time_features(future_times)

    predictions = np.empty(horizon, dtype=np.float64)
    with torch.no_grad():
        for step in range(horizon):
            predicted_scaled = bundle.model(torch.from_numpy(window).unsqueeze(0)).item()
            predicted_kw = max(0.0, float(bundle.unscale(predicted_scaled)))
            predictions[step] = predicted_kw

            next_row = np.concatenate([[bundle.scale(predicted_kw)], future_features[step]]).astype(np.float32)
            window = np.vstack([window[1:], next_row])
    return predictions


def predict_one_step(bundle: ModelBundle, windows: np.ndarray, batch_size: int = 2048) -> np.ndarray:
    """Teacher-forced next-hour predictions (kW) for a batch of model windows."""
    outputs = []
    with torch.no_grad():
        for start in range(0, len(windows), batch_size):
            batch = torch.from_numpy(windows[start:start + batch_size])
            outputs.append(bundle.model(batch).numpy().reshape(-1))
    return bundle.unscale(np.concatenate(outputs))


class HourlyData:
    """The hourly series from ``prepare_data.py`` plus the notebook's split."""

    def __init__(self, path: Path = DATA_PATH):
        if not path.is_file():
            raise FileNotFoundError(
                f"Hourly data not found: {path}. Run prepare_data.py on the raw UCI file first."
            )
        frame = pd.read_csv(path, parse_dates=["Datetime"], index_col="Datetime")
        self.series: pd.Series = frame[TARGET].astype(np.float64)
        self.index: pd.DatetimeIndex = self.series.index
        self.values: np.ndarray = self.series.to_numpy()

        total = len(self.series)
        self.train_size = int(total * TRAIN_RATIO)
        self.val_size = int(total * VAL_RATIO)
        self.test_start = self.train_size + self.val_size

    @property
    def start(self) -> pd.Timestamp:
        return self.index[0]

    @property
    def end(self) -> pd.Timestamp:
        return self.index[-1]

    def position(self, timestamp) -> int:
        """Row of an hourly timestamp; may be len(series) or more past the end."""
        hours = (pd.Timestamp(timestamp) - self.start) / pd.Timedelta(hours=1)
        return int(hours)

    def split_of(self, position: int) -> str:
        if position < self.train_size:
            return "train"
        if position < self.test_start:
            return "validation"
        return "test"

    def split_ranges(self) -> dict:
        bounds = {
            "train": (0, self.train_size),
            "validation": (self.train_size, self.test_start),
            "test": (self.test_start, len(self.series)),
        }
        return {
            name: {
                "start": self.index[lo].isoformat(),
                "end": self.index[hi - 1].isoformat(),
                "hours": hi - lo,
            }
            for name, (lo, hi) in bounds.items()
        }
