"""Measure the LSTM checkpoint's accuracy on the held-out test split.

Usage::

    .venv/Scripts/python.exe evaluate.py [--output reports/accuracy.json]

Two evaluations, both following ``energy_prediction.ipynb``:

1. One-step (cells 18-24): every 24-hour window in the split predicts the next
   hour from real readings (teacher forcing). Compared with a naive baseline
   (the previous hour) and a seasonal baseline (the same hour yesterday).
2. Recursive multi-horizon (cell 30): forecasts start every 24 h from the
   beginning of the test split, feed their own predictions back in, and are
   compared with the actual readings for 1 h / 24 h / 7 d / 30 d. Baselines:
   repeat the last hour (naive) and repeat the last 24-hour profile
   (seasonal).
"""

from __future__ import annotations

import argparse
import json
from pathlib import Path

import numpy as np

from forecaster import BASE_DIR, HourlyData, build_window, forecast_consumption, load_bundle, predict_one_step

DEFAULT_OUTPUT = BASE_DIR / "reports" / "accuracy.json"

HORIZONS = {"1 Hour": 1, "24 Hours": 24, "7 Days": 168, "30 Days": 720}
MAX_WINDOWS = {"1 Hour": 100, "24 Hours": 30, "7 Days": 8, "30 Days": 3}
TOLERANCES = (0.1, 0.2, 0.3, 0.5)
MAPE_THRESHOLD = 0.1


def metrics(actual: np.ndarray, predicted: np.ndarray) -> dict:
    actual = np.asarray(actual, dtype=np.float64)
    predicted = np.asarray(predicted, dtype=np.float64)
    errors = predicted - actual
    abs_errors = np.abs(errors)
    ss_res = float(np.sum(errors ** 2))
    ss_tot = float(np.sum((actual - actual.mean()) ** 2))
    valid = np.abs(actual) >= MAPE_THRESHOLD
    result = {
        "mae_kw": float(abs_errors.mean()),
        "rmse_kw": float(np.sqrt(np.mean(errors ** 2))),
        "r2": 1 - ss_res / ss_tot if ss_tot > 0 else float("nan"),
        "mape_pct": float(np.mean(abs_errors[valid] / actual[valid]) * 100) if valid.any() else float("nan"),
        "n": int(len(actual)),
    }
    for tol in TOLERANCES:
        result[f"within_{tol:.1f}_kw_pct"] = float(np.mean(abs_errors <= tol) * 100)
    return result


def split_bounds(data: HourlyData) -> dict:
    return {
        "train": (0, data.train_size),
        "validation": (data.train_size, data.test_start),
        "test": (data.test_start, len(data.values)),
    }


def one_step(bundle, data: HourlyData, start: int, end: int) -> dict:
    """Teacher-forced next-hour evaluation for target rows start..end-1.

    Like the notebook, windows may reach back into the previous split for
    context, and windows or targets containing a missing hour are skipped.
    """
    seq_len = bundle.sequence_length
    values = data.values
    origins = [
        i for i in range(max(start, seq_len), end)
        if np.isfinite(values[i - seq_len:i]).all() and np.isfinite(values[i])
    ]
    windows = np.stack([build_window(bundle, values[i - seq_len:i], data.index[i - 1]) for i in origins])
    actual = values[origins]
    predicted = predict_one_step(bundle, windows)
    naive = values[[i - 1 for i in origins]]
    seasonal = values[[i - 24 for i in origins]]
    return {
        "windows": len(origins),
        "lstm": metrics(actual, predicted),
        "naive_previous_hour": metrics(actual, naive),
        "seasonal_same_hour_yesterday": metrics(actual, seasonal),
    }


def multi_horizon(bundle, data: HourlyData) -> list[dict]:
    seq_len = bundle.sequence_length
    values = data.values
    rows = []
    for name, horizon in HORIZONS.items():
        actual_all, lstm_all, naive_all, seasonal_all = [], [], [], []
        windows = 0
        for origin in range(data.test_start, len(values) - horizon + 1, 24):
            history = values[origin - seq_len:origin]
            actual = values[origin:origin + horizon]
            if not (np.isfinite(history).all() and np.isfinite(actual).all()):
                continue
            actual_all.append(actual)
            lstm_all.append(forecast_consumption(bundle, history, horizon, data.index[origin - 1]))
            naive_all.append(np.full(horizon, history[-1]))
            seasonal_all.append(np.resize(history[-24:], horizon))
            windows += 1
            if windows >= MAX_WINDOWS[name]:
                break
        actual = np.concatenate(actual_all)
        lstm = np.concatenate(lstm_all)
        rows.append({
            "duration": name,
            "horizon_hours": horizon,
            "windows": windows,
            "lstm": metrics(actual, lstm),
            "naive_last_hour": metrics(actual, np.concatenate(naive_all)),
            "seasonal_repeat_last_day": metrics(actual, np.concatenate(seasonal_all)),
            "energy_kwh": {
                "actual": float(actual.sum()),
                "lstm": float(lstm.sum()),
                "error_pct": float((lstm.sum() - actual.sum()) / actual.sum() * 100),
            },
        })
    return rows


def print_report(report: dict) -> None:
    test = report["one_step"]["test"]
    print(f"\nModel: hidden_size={report['model']['hidden_size']}, "
          f"num_layers={report['model']['num_layers']}, sequence_length={report['model']['sequence_length']}")
    print(f"\nOne-step (next hour, teacher-forced) on the TEST split: {test['windows']} windows")
    header = f"{'method':32} {'MAE':>7} {'RMSE':>7} {'R2':>7} {'MAPE%':>7} " + " ".join(
        f"{'±' + format(t, '.1f'):>6}" for t in TOLERANCES)
    print(header)
    for key, label in [("lstm", "LSTM"), ("naive_previous_hour", "Naive (previous hour)"),
                       ("seasonal_same_hour_yesterday", "Seasonal (same hour yesterday)")]:
        m = test[key]
        print(f"{label:32} {m['mae_kw']:7.3f} {m['rmse_kw']:7.3f} {m['r2']:7.3f} {m['mape_pct']:7.1f} " +
              " ".join(f"{m[f'within_{t:.1f}_kw_pct']:6.1f}" for t in TOLERANCES))

    print("\nOne-step MAE / RMSE by split (overfitting check):")
    for split, res in report["one_step"].items():
        print(f"  {split:10} LSTM {res['lstm']['mae_kw']:.3f} / {res['lstm']['rmse_kw']:.3f}   "
              f"naive {res['naive_previous_hour']['mae_kw']:.3f} / {res['naive_previous_hour']['rmse_kw']:.3f}")

    print("\nRecursive multi-horizon on the TEST split (notebook cell 30 method):")
    print(f"{'horizon':9} {'win':>4} {'LSTM MAE':>9} {'RMSE':>6} {'±0.5%':>6} {'MAPE%':>6} "
          f"{'naive MAE':>9} {'seas MAE':>9} {'kWh err%':>8}")
    for row in report["multi_horizon"]:
        m = row["lstm"]
        print(f"{row['duration']:9} {row['windows']:4} {m['mae_kw']:9.3f} {m['rmse_kw']:6.3f} "
              f"{m['within_0.5_kw_pct']:6.1f} {m['mape_pct']:6.1f} "
              f"{row['naive_last_hour']['mae_kw']:9.3f} {row['seasonal_repeat_last_day']['mae_kw']:9.3f} "
              f"{row['energy_kwh']['error_pct']:8.1f}")

    print("\nVerdict:")
    for line in report["verdict"]:
        print("  -", line)


def verdict(report: dict) -> list[str]:
    test = report["one_step"]["test"]
    lines = []
    for key, label in [("naive_previous_hour", "naive previous-hour"),
                       ("seasonal_same_hour_yesterday", "seasonal same-hour-yesterday")]:
        lstm, base = test["lstm"], test[key]
        beats = lstm["mae_kw"] < base["mae_kw"] and lstm["rmse_kw"] < base["rmse_kw"]
        lines.append(
            f"One-step: LSTM {'beats' if beats else 'does NOT beat'} the {label} baseline "
            f"(MAE {lstm['mae_kw']:.3f} vs {base['mae_kw']:.3f} kW, "
            f"RMSE {lstm['rmse_kw']:.3f} vs {base['rmse_kw']:.3f} kW)."
        )
    for row in report["multi_horizon"]:
        best = min(row["naive_last_hour"]["mae_kw"], row["seasonal_repeat_last_day"]["mae_kw"])
        lines.append(
            f"{row['duration']}: LSTM MAE {row['lstm']['mae_kw']:.3f} vs best baseline {best:.3f} kW "
            f"({'better' if row['lstm']['mae_kw'] < best else 'worse'})."
        )
    return lines


def main() -> None:
    parser = argparse.ArgumentParser(description="Evaluate the LSTM on the test split")
    parser.add_argument("--output", type=Path, default=DEFAULT_OUTPUT)
    args = parser.parse_args()

    bundle = load_bundle()
    data = HourlyData()
    report = {
        "model": bundle.config,
        "data": {"hours": len(data.values), "splits": data.split_ranges()},
        "one_step": {name: one_step(bundle, data, lo, hi) for name, (lo, hi) in split_bounds(data).items()},
        "multi_horizon": multi_horizon(bundle, data),
        "notebook_reference_hidden64": {
            "note": "Numbers the notebook printed for the hidden-64 model it trained, not this checkpoint.",
            "lstm": {"mae_kw": 0.345, "rmse_kw": 0.491, "r2": 0.526},
            "naive_previous_hour": {"mae_kw": 0.389, "rmse_kw": 0.588},
        },
    }
    report["verdict"] = verdict(report)

    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(report, indent=2), encoding="utf-8")
    print_report(report)
    print(f"\nSaved {args.output}")


if __name__ == "__main__":
    main()
