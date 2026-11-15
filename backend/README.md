# EcoPulse forecast backend

FastAPI service that serves forecasts from the PyTorch LSTM trained in
`ShristColab/LSTM_proj/energy_prediction.ipynb` on the UCI *Individual
Household Electric Power Consumption* dataset.

## Setup (Windows, from this folder)

```bash
py -3.11 -m venv .venv
.venv/Scripts/python.exe -m pip install torch --index-url https://download.pytorch.org/whl/cpu
.venv/Scripts/python.exe -m pip install -r requirements-dev.txt
```

## Run

```bash
.venv/Scripts/python.exe -m uvicorn main:app --port 8000
```

Interactive docs: <http://localhost:8000/docs>.

| Endpoint | What it does |
|---|---|
| `GET /` | Liveness message |
| `GET /health` | Model config (read from the checkpoint), data range, train/validation/test split |
| `GET /forecast?date=YYYY-MM-DD&horizon_hours=N` | Forecast starting at midnight of `date` from the 24 dataset hours before it; `N` is 1-720. Returns `history`, `forecast` (predicted and actual kW per hour), `summary`, `accuracy` vs actuals and the `data_split` of the date. Gaps of up to 3 hours in the history are interpolated; longer gaps return 422. Valid dates: 2006-12-18 to 2010-11-26. |
| `POST /predict` | Forecast from your own data: `{"history": [24 kW values], "last_timestamp": "2010-10-01T23:00:00", "horizon_hours": 24}` |

The Flutter app calls `/forecast` (see `lib/controller/prediction_api.dart`).

## Files

| File | Purpose |
|---|---|
| `forecaster.py` | Loads the checkpoint (architecture from its saved config) and scaler; recursive forecast identical to the notebook's `forecast_consumption` (checked by `tests/test_model.py`) |
| `main.py` | The API |
| `prepare_data.py` | Rebuilds `data/hourly_power.csv` from the raw UCI file (hourly means; hours with < 45 valid minutes set to missing) |
| `evaluate.py` | Accuracy report on the test split, saved to `reports/accuracy.json` |
| `check_model.py` | Quick load-and-predict sanity check |

The raw dataset (133 MB) is not committed. To rebuild the hourly CSV:

```bash
.venv/Scripts/python.exe prepare_data.py path/to/household_power_consumption.txt
```

## Tests

```bash
.venv/Scripts/python.exe -m pytest
```

## Accuracy (checkpoint `lstm_model_cyclical.pth`, hidden size 32)

Measured by `evaluate.py` on the **test split** (last 15 % of hours,
2010-04-24 17:00 to 2010-11-26 21:00, never seen in training).

**One-step (next hour from 24 real hours), 4,932 windows**

| Method | MAE (kW) | RMSE (kW) | R² | MAPE | within ±0.1 | ±0.2 | ±0.3 | ±0.5 kW |
|---|---|---|---|---|---|---|---|---|
| **LSTM** | **0.353** | **0.492** | **0.525** | 51.2 % | 22.9 % | 43.0 % | 57.2 % | 74.9 % |
| Naive (previous hour) | 0.389 | 0.588 | 0.320 | 46.7 % | 36.3 % | 48.4 % | 56.4 % | 68.9 % |
| Seasonal (same hour yesterday) | 0.513 | 0.764 | -0.146 | 66.7 % | 29.6 % | 40.7 % | 48.4 % | 61.7 % |

The LSTM beats both baselines on MAE, RMSE and R². The naive baseline is
better on MAPE and on the tight ±0.1/±0.2 kW bands: when consumption is flat
and low, "same as last hour" is very close, while the LSTM smooths. The naive
numbers match the notebook's (0.389 / 0.588), so the windows are the same.

**Recursive multi-horizon (the model feeds on its own predictions)**,
origins every 24 h from the start of the test split, as in notebook cell 30:

| Horizon | Windows | LSTM MAE | LSTM RMSE | within ±0.5 kW | Naive MAE | Seasonal MAE | Total kWh error |
|---|---|---|---|---|---|---|---|
| 1 hour | 100 | 0.402 | 0.528 | 72.0 % | **0.358** | 0.555 | +9 % |
| 24 hours | 30 | **0.494** | 0.667 | 64.2 % | 0.668 | 0.636 | +11 % |
| 7 days | 8 | **0.581** | 0.762 | 54.3 % | 0.596 | 0.691 | +31 % |
| 30 days | 3 | **0.540** | 0.716 | 58.3 % | 0.612 | 0.793 | +27 % |

Naive = repeat the last hour; seasonal = repeat the last 24-hour profile.

What this means:

* Next-hour predictions are clearly better than the baselines.
* For 24 h to 30 days the LSTM has the lowest hourly error, but its forecast
  settles into a generic daily profile, so it cannot know about specific
  events (holidays, appliances run on a given day).
* Over 7 and 30 days it **over-estimates total energy by about 30 %** on the
  test period (spring to autumn 2010, when this household used less power
  than the multi-year average the model learned). Treat long-range kWh totals
  as rough.
* For the 1-hour case starting at 17:00 every day, "same as last hour" was
  slightly better than the LSTM over these 100 windows.

For comparison, the notebook printed MAE 0.345 / RMSE 0.491 / R² 0.526 for the
hidden-64 model it trains now; this hidden-32 checkpoint is very close
(0.353 / 0.492 / 0.525).
