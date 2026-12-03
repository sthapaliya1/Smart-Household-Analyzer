
# EcoPulse — LSTM Testing Results

## 1. Overview

This document summarizes the training and testing results of
the LSTM model developed for EcoPulse.

The model uses the previous 24 hours of historical data to
predict household electricity consumption for the next hour.

It also supports forecasting over four durations:
1 hour, 24 hours, 7 days, and 30 days.

---

**Two models:** The model in the app
(`lstm_model_cyclical.pth`) has 32 hidden units. Its scores
are in the table just below. The settings and scores in
Sections 2 to 7 were recorded from a training run listed
with 64 hidden units, so they may not match the app.

### Test results for the model in the app (32 units)

These use every usable hour in the last 15% of the data
(April 24 to November 26, 2010), predicting one hour ahead.

| Metric | LSTM | Naive Baseline |
|---|---:|---:|
| MAE (kW) | 0.353 | 0.389 |
| RMSE (kW) | 0.492 | 0.588 |
| R² Score | 0.525 | 0.320 |
| Within ±0.5 kW | 74.9% | 68.9% |

---

## 2. Model Configuration

| Parameter | Value |
|---|---|
| Model | LSTM (PyTorch) |
| Input sequence length | 24 hours |
| Input features | 5 (verify feature_columns) |
| LSTM layers | 2 |
| Hidden size | 32 in the app; 64 in the recorded run |
| Optimizer | Adam |
| Learning rate | 0.0005 |
| Loss function | Mean Squared Error |
| Maximum epochs | 100 |
| Early stopping patience | 10 |
| Best epoch | 96 |

### Training Results

| Metric | Value |
|---|---:|
| Training loss at best epoch | 0.007644 |
| Best validation loss | 0.007086 |
| Final epoch training loss | 0.007643 |
| Final epoch validation loss | 0.007211 |

The lowest validation loss occurred at epoch 96.
Although training continued to epoch 100, the best
validation performance was achieved at epoch 96.

---

## 3. LSTM Test Performance

| Metric | Result |
|---|---:|
| MAE | 0.3487 kW |
| RMSE | 0.4935 kW |
| R² Score | 0.5215 |

The model achieved an average absolute prediction error
of approximately 0.35 kW.

The R² score indicates that the model explains
approximately 52.15% of the variation in the
evaluated electricity consumption data.

R² is not a direct measure of prediction accuracy.

---

## 4. Comparison with Naive Baseline

| Metric | LSTM | Naive Baseline |
|---|---:|---:|
| MAE (kW) | 0.3487 | 0.3892 |
| RMSE (kW) | 0.4935 | 0.5884 |

The LSTM achieved lower prediction errors than
the naive baseline in this evaluation.

---

## 5. Prediction Error Tolerance

| Error Range | Predictions Within Range |
|---|---:|
| ±0.1 kW | 27.25% |
| ±0.2 kW | 43.67% |
| ±0.3 kW | 57.48% |
| ±0.5 kW | 74.82% |

Approximately 74.82% of predictions were within
±0.5 kW of the actual electricity readings.

This is a tolerance-based performance metric,
not an overall accuracy percentage.

---

## 6. Multi-Horizon Forecasting Results

The following evaluation compares the LSTM
against a seasonal baseline using 30 validation
windows for each duration.

| Duration | LSTM MAE (kW) | LSTM RMSE (kW) | Within ±0.5 kW (%) |
|---|---:|---:|---:|
| 1 Hour | 0.407 | 0.538 | 70.00 |
| 24 Hours | 0.419 | 0.575 | 68.33 |
| 7 Days | 0.459 | 0.616 | 62.32 |
| 30 Days | 0.484 | 0.661 | 60.44 |

The LSTM achieved lower MAE and RMSE than the
seasonal baseline across all four horizons
in this evaluation.

Forecasting errors generally increased for
longer prediction durations.

---

## 7. Example Electricity Forecasts

| Duration | Average Power (kW) | Total Energy (kWh) |
|---|---:|---:|
| 1 Hour | 1.4730 | 1.4730 |
| 24 Hours | 1.3273 | 31.8551 |
| 7 Days | 1.2695 | 213.2710 |
| 30 Days | 1.2971 | 933.9359 |

These are model-generated estimates, not actual
future electricity readings.

Average power is measured in kW, while total
predicted energy is measured in kWh.

---

## 8. Limitations

- The model uses historical electricity data from one household.
- The dataset ends in November 2010.
- Prediction errors may increase for longer horizons.
- Future electricity consumption cannot be predicted with certainty.
- The model does not automatically receive live smart-meter data.

---

## 9. Conclusion

The EcoPulse LSTM model successfully completed
training and evaluation.

The best validation performance was achieved
at epoch 96, and the model produced lower errors
than the evaluated naive and seasonal baselines.

The trained model is integrated with the Python
backend to provide electricity consumption
forecasts within the Flutter application.
