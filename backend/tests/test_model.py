"""Model-level checks: notebook parity and an accuracy regression guard."""

import numpy as np
import pandas as pd
import pytest
import torch

from forecaster import forecast_consumption


def notebook_forecast(bundle, history, horizon, last_timestamp):
    """Literal port of forecast_consumption from energy_prediction.ipynb cell 27."""
    model, scaler, seq_len = bundle.model, bundle.scaler, bundle.sequence_length

    def make_time_features(timestamps):
        timestamps = pd.DatetimeIndex(timestamps)
        hour, day = timestamps.hour, timestamps.day_of_week
        return pd.DataFrame({
            "Hour_sin": np.sin(2 * np.pi * hour / 24),
            "Hour_cos": np.cos(2 * np.pi * hour / 24),
            "Day_sin": np.sin(2 * np.pi * day / 7),
            "Day_cos": np.cos(2 * np.pi * day / 7),
        })

    history = np.asarray(history, dtype=np.float32).reshape(-1)
    last_timestamp = pd.Timestamp(last_timestamp)
    history_times = pd.date_range(end=last_timestamp, periods=seq_len, freq="h")
    time_features = make_time_features(history_times)
    scaled_power = scaler.transform(pd.DataFrame({"Global_active_power": history})).flatten()
    window = np.column_stack([
        scaled_power, time_features[["Hour_sin", "Hour_cos", "Day_sin", "Day_cos"]].to_numpy()
    ]).astype(np.float32)

    out = []
    with torch.no_grad():
        for step in range(horizon):
            predicted_scaled = model(torch.tensor(window, dtype=torch.float32).unsqueeze(0)).item()
            predicted_kw = scaler.inverse_transform(
                pd.DataFrame({"Global_active_power": [predicted_scaled]}))[0, 0]
            predicted_kw = max(0.0, predicted_kw)
            out.append(predicted_kw)
            next_features = make_time_features([last_timestamp + pd.Timedelta(hours=step + 1)])
            next_scaled = scaler.transform(pd.DataFrame({"Global_active_power": [predicted_kw]}))[0, 0]
            next_row = np.array([
                next_scaled,
                next_features["Hour_sin"].iloc[0], next_features["Hour_cos"].iloc[0],
                next_features["Day_sin"].iloc[0], next_features["Day_cos"].iloc[0],
            ], dtype=np.float32)
            window = np.vstack([window[1:], next_row])
    return np.array(out)


def test_model_built_from_checkpoint_config(bundle):
    lstm = bundle.model.lstm
    assert lstm.input_size == bundle.config["input_size"]
    assert lstm.hidden_size == bundle.config["hidden_size"]
    assert lstm.num_layers == bundle.config["num_layers"]


@pytest.mark.parametrize("origin_date", ["2008-03-10", "2010-10-01"])
def test_forecast_matches_notebook_implementation(bundle, data, origin_date):
    origin = data.position(pd.Timestamp(origin_date))
    history = data.values[origin - 24:origin]
    last = data.index[origin - 1]
    ours = forecast_consumption(bundle, history, 48, last)
    theirs = notebook_forecast(bundle, history, 48, last)
    np.testing.assert_allclose(ours, theirs, atol=1e-5)


def test_one_step_beats_naive_baseline_on_test_split(bundle, data):
    """Regression guard: on unseen data the LSTM must beat 'repeat the previous hour'."""
    from evaluate import one_step

    result = one_step(bundle, data, data.test_start, len(data.values))
    assert result["windows"] > 4000
    lstm, naive = result["lstm"], result["naive_previous_hour"]
    assert lstm["mae_kw"] < naive["mae_kw"]
    assert lstm["rmse_kw"] < naive["rmse_kw"]
    # Same windows as the notebook, so the naive baseline matches its printout.
    assert naive["mae_kw"] == pytest.approx(0.389, abs=0.001)
    assert naive["rmse_kw"] == pytest.approx(0.588, abs=0.001)
