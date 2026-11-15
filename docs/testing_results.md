# EcoPulse — Testing and Evaluation Results

## 1. Overview

This document records machine learning evaluation results and application testing for the EcoPulse Smart Household Energy Analyzer.

Testing focuses on:

- LSTM forecasting performance
- Multiple prediction horizons
- Flutter–Python communication
- Historical data retrieval
- Application functionality
- Error handling and reliability

---

## 2. Machine Learning Evaluation

### Evaluation Metrics

The model is evaluated using:

| Metric         | Purpose                                                     |
| -------------- | ----------------------------------------------------------- |
| MAE            | Average absolute prediction error                           |
| RMSE           | Error metric emphasizing larger deviations                  |
| MAPE           | Average percentage prediction error                         |
| Within ±0.5 kW | Percentage of predictions within a specified absolute error |

Lower MAE and RMSE generally indicate better prediction performance.

A higher percentage within ±0.5 kW indicates more predictions meet that tolerance.

MAPE must be interpreted carefully when actual consumption values are near zero.

---

## 3. Hyperparameter Tuning Results

### Tuned Model — Development Experiment

The following results were recorded during the LSTM tuning experiments.

| Horizon  | Windows | MAE (kW) | RMSE (kW) | MAPE (%) | Within ±0.5 kW (%) |
| -------- | ------: | -------: | --------: | -------: | -----------------: |
| 1 Hour   |     100 |     0.42 |      0.54 |    69.29 |              68.00 |
| 24 Hours |      30 |     0.50 |      0.68 |    70.17 |              62.08 |
| 7 Days   |       8 |     0.57 |      0.77 |    98.70 |              53.87 |
| 30 Days  |       3 |     0.53 |      0.72 |    80.12 |              57.13 |

**Important:** These are previously recorded experimental results. Before reporting them as final performance, confirm that they correspond to the deployed checkpoint and the intended evaluation dataset.

The longer-horizon results are based on fewer evaluation windows, so comparisons should consider sample size.

### Evaluation Interpretation

The experiments demonstrated that the LSTM can learn useful consumption patterns from historical data.

Forecast errors vary by prediction horizon.

Longer-range forecasting introduces additional uncertainty, particularly when forecasts depend on previous predictions.

The within-±0.5-kW metric is a tolerance-based measure and should not be presented as universal model accuracy.

---

## 4. Common-Window Evaluation

A separate experiment evaluated prediction horizons on six common validation windows.

| Horizon  | MAE (kW) | RMSE (kW) | Within ±0.5 kW (%) |
| -------- | -------: | --------: | -----------------: |
| 1 Hour   |    0.161 |     0.264 |             83.333 |
| 24 Hours |    0.438 |     0.608 |             66.667 |
| 7 Days   |    0.464 |     0.652 |             63.393 |
| 30 Days  |    0.479 |     0.663 |             61.782 |

These results were recorded under a different evaluation procedure from the previous table.

They should not be mixed into a single overall performance score without accounting for the evaluation differences.

---

## 5. Final Model Verification

Before final submission, record the following:

| Item                   | Final Verified Value |
| ---------------------- | -------------------- |
| Final model checkpoint | To verify            |
| Best training epoch    | To verify            |
| Final training loss    | To verify            |
| Final validation loss  | To verify            |
| Test MAE               | To verify            |
| Test RMSE              | To verify            |
| Test R²                | To verify            |
| Input sequence length  | To verify            |
| Evaluation dataset     | To verify            |

The final results should be computed from the saved checkpoint using an evaluation procedure that does not include data leakage.

---

## 6. Flutter Application Testing

The following test cases should be executed against the final application.

Mark a test as passed only after verifying the actual behavior.

| Test ID | Test Case                   | Expected Result                                | Status       |
| ------- | --------------------------- | ---------------------------------------------- | ------------ |
| T01     | Launch Flutter app          | Application launches successfully              | Not verified |
| T02     | User login                  | Valid user can authenticate                    | Not verified |
| T03     | User logout                 | Session ends correctly                         | Not verified |
| T04     | Open dashboard              | Dashboard loads correctly                      | Not verified |
| T05     | Open energy breakdown       | Breakdown interface renders correctly          | Not verified |
| T06     | Open usage history          | Historical readings are displayed              | Not verified |
| T07     | Select historical date      | Requested historical data is displayed         | Not verified |
| T08     | Select unavailable date     | Clear unavailable-data message is displayed    | Not verified |
| T09     | Generate 1-hour prediction  | Forecast is returned and displayed             | Not verified |
| T10     | Generate 24-hour prediction | Forecast is returned and displayed             | Not verified |
| T11     | Generate 7-day prediction   | Forecast is returned and displayed             | Not verified |
| T12     | Generate 30-day prediction  | Forecast is returned and displayed             | Not verified |
| T13     | Backend unavailable         | Application handles connection failure         | Not verified |
| T14     | Invalid backend response    | Application handles unexpected response safely | Not verified |

---

## 7. Backend API Testing

### Historical Data Requests

Verify that the backend:

- Accepts valid historical date or interval requests.
- Returns readings from the available dataset.
- Handles unavailable historical dates.
- Produces correctly structured responses.
- Returns understandable error messages.

### Prediction Requests

Verify that the backend:

- Accepts valid prediction requests.
- Supports the required forecast horizons.
- Loads the trained LSTM successfully.
- Generates numerical predictions.
- Returns values in the expected units.
- Handles invalid requests and missing resources.

### Test Evidence

Record the API endpoint, input parameters, response code, and representative response for each verified test.

---

## 8. Integration Testing

Integration testing verifies that Flutter and Python communicate successfully.

### Historical Data Integration

Test procedure:

1. Start the Python backend.
2. Launch the Flutter application.
3. Open Usage History.
4. Select a supported historical date.
5. Confirm that actual dataset readings are returned.
6. Check whether the chart and summary values correspond to the backend response.

### Prediction Integration

Test procedure:

1. Start the backend with the required model resources.
2. Open the Flutter prediction screen.
3. Select a forecast horizon.
4. Request a prediction.
5. Verify the backend response.
6. Confirm that the Flutter interface displays the returned forecast values correctly.

### Out-of-Range Date Testing

Verify that the application distinguishes:

- Dates with historical observations
- Dates outside the recorded dataset
- Dates or requests intended for forecasting

Historical observations must not be fabricated for unsupported dates.

---

## 9. Known Limitations

- Historical data covers a limited collection period.
- The LSTM was developed using one household's data.
- Model performance depends on the forecasting horizon and evaluation method.
- Longer forecasts may have higher uncertainty.
- The application requires access to backend functionality.
- Real-time electricity monitoring is not implemented through a live smart meter.
- Final system-level testing must be completed before the application is considered fully validated.

---

## 10. Remaining Verification Tasks

- [ ] Confirm deployed model checkpoint.
- [ ] Confirm final held-out test metrics.
- [ ] Verify backend startup and API endpoints.
- [ ] Test historical data retrieval.
- [ ] Test all prediction horizons.
- [ ] Test frontend error handling.
- [ ] Complete authentication testing.
- [ ] Capture application screenshots.
- [ ] Record any remaining bugs and their resolutions.

---

## 11. Conclusion

EcoPulse combines historical electricity analysis and LSTM-based consumption forecasting in a Flutter application.

Initial model experiments provided quantitative evaluation results across different forecasting horizons.

Final testing will establish whether the complete application functions consistently across authentication, data retrieval, prediction, and visualization workflows.
