
from pathlib import Path

import joblib
import numpy as np
import pandas as pd
import torch

from model import LSTMModel


BASE_DIR = Path(__file__).resolve().parent

MODEL_PATH = BASE_DIR / "models" / "lstm_model_cyclical.pth"
SCALER_PATH = BASE_DIR / "models" / "scaler_cyclical.pkl"

FORECAST_HORIZONS = {
    "1 Hour": 1,
    "24 Hours": 24,
    "7 Days": 168,
    "30 Days": 720,
}

# Load model checkpoint and trained scaler
checkpoint = torch.load(
    MODEL_PATH,
    map_location="cpu",
    weights_only=True
)

scaler = joblib.load(SCALER_PATH)

feature_columns = checkpoint["feature_columns"]
sequence_length = checkpoint["sequence_length"]

model = LSTMModel(
    input_size=checkpoint["input_size"],
    hidden_size=checkpoint["hidden_size"],
    num_layers=checkpoint["num_layers"],
    output_size=checkpoint["output_size"],
)

model.load_state_dict(checkpoint["model_state_dict"])
model.eval()


def make_features(timestamp, power_scaled):
    """Create model features in training column order."""

    hour = timestamp.hour
    day = timestamp.dayofweek

    feature_values = {
        "Global_active_power": power_scaled,
        "Hour_sin": np.sin(2 * np.pi * hour / 24),
        "Hour_cos": np.cos(2 * np.pi * hour / 24),
        "Day_sin": np.sin(2 * np.pi * day / 7),
        "Day_cos": np.cos(2 * np.pi * day / 7),
    }

    return [
        feature_values[name]
        for name in feature_columns
    ]


def predict_consumption(history, last_timestamp, duration):
    """Forecast future hourly electricity consumption."""

    if duration not in FORECAST_HORIZONS:
        raise ValueError("Unsupported forecast duration")

    history = np.asarray(history, dtype=float)

    if len(history) != sequence_length:
        raise ValueError(
            f"Expected {sequence_length} hourly readings"
        )

    if not np.isfinite(history).all():
        raise ValueError("History contains invalid values")

    if (history < 0).any():
        raise ValueError("Electricity readings cannot be negative")

    last_timestamp = pd.Timestamp(last_timestamp)

    if last_timestamp.tzinfo is not None:
        raise ValueError(
            "Use timestamps without timezone offsets"
        )

    if (
        last_timestamp.minute != 0
        or last_timestamp.second != 0
        or last_timestamp.microsecond != 0
    ):
        raise ValueError("Timestamp must be aligned to an hour")


    
    scaled_history = scaler.transform(
    pd.DataFrame(
        history.reshape(-1, 1),
        columns=["Global_active_power"]
    )
).flatten()
    
    
    timestamps = pd.date_range(
        end=last_timestamp,
        periods=sequence_length,
        freq="h"
    )

    sequence = np.array([
        make_features(timestamp, power)
        for timestamp, power in zip(
            timestamps, scaled_history
        )
    ], dtype=np.float32)

    horizon = FORECAST_HORIZONS[duration]
    predictions = []

    with torch.no_grad():
        for step in range(horizon):

            x = torch.tensor(
                sequence,
                dtype=torch.float32
            ).unsqueeze(0)

            predicted_scaled = model(x).item()

            predicted_kw = scaler.inverse_transform(
                np.array([[predicted_scaled]])
            )[0, 0]

            predictions.append(float(predicted_kw))

            next_timestamp = last_timestamp + pd.Timedelta(
                hours=step + 1
            )

            next_features = make_features(
                next_timestamp,
                predicted_scaled
            )

            sequence = np.vstack([
                sequence[1:],
                np.array(next_features, dtype=np.float32)
            ])

    return predictions
