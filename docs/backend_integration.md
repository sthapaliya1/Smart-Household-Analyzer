# Backend Integration — Flutter and Python

## 1. Overview

EcoPulse uses a Flutter frontend and a Python backend to provide historical electricity analysis and machine learning-based energy predictions.

The Flutter application handles user interaction and data visualization, while the Python backend processes historical readings and performs LSTM inference.

## 2. System Architecture

```text
             EcoPulse Flutter App
                      |
                      v
                Dart Services
                      |
                      v
                 HTTP Requests
                      |
                      v
                 Python Backend
                      |
          +-----------+-----------+
          |                       |
          v                       v
   Historical Data          LSTM Predictor
   Processing Module        PyTorch Model
          |                       |
          v                       v
    Historical CSV          Model Forecasts
          |                       |
          +-----------+-----------+
                      |
                      v
                API Response
                      |
                      v
              Flutter Interface
```

## 3. Backend Components

### 3.1 `backend/main.py`

This file serves as the main backend application entry point.

Its responsibilities include:

- Initializing backend functionality
- Handling API requests
- Connecting API routes with historical data processing
- Connecting prediction requests with LSTM inference
- Returning responses to the Flutter application

**API framework:** To be confirmed from `main.py`.

### 3.2 `backend/predictor.py`

This module implements the prediction functionality.

Its responsibilities include:

- Accessing the trained LSTM model
- Preparing data for model inference
- Generating electricity consumption predictions
- Supporting the required forecast horizons
- Returning prediction values for presentation in Flutter

### 3.3 `backend/historical_data.py`

This module handles the application's historical electricity data.

Its responsibilities include:

- Accessing processed historical readings
- Retrieving data for requested dates or intervals
- Preparing historical consumption information
- Providing data for the Flutter usage history interface

### 3.4 `backend/models/`

This directory contains resources used by the backend.

One known resource is:

`hourly_consumption.csv`

This file contains processed hourly electricity consumption readings.

The exact trained model and scaler artifact filenames should be documented after verifying the repository.

---

## 4. Flutter Application Components

### `predictionscreen.dart`

Provides the user interface for electricity forecasting.

The user can select a forecast horizon and view predictions returned by the backend.

### `usagehistoryscreen.dart`

Displays historical electricity consumption and allows exploration of supported time intervals.

### `dashboardscreen.dart`

Presents the primary application dashboard and consumption information.

### `energybreakdownscreen.dart`

Displays consumption breakdown information through the user interface.

### `lib/services/`

Contains service-layer functionality used to communicate with backend components.

Known integration work includes services for historical readings and prediction-related requests.

The exact filenames and classes should be checked against the current repository.

---

## 5. Communication Workflow

### Historical Data

1. The user opens Usage History.
2. The user selects a date or time interval.
3. Flutter requests historical electricity information.
4. The backend accesses the historical data module.
5. The module retrieves relevant observations from the available dataset.
6. The backend returns the results.
7. Flutter processes and displays the data.

### LSTM Forecasting

1. The user opens Energy Prediction.
2. The user selects a prediction horizon.
3. Flutter sends a prediction request to the backend.
4. The backend prepares the required model input.
5. The LSTM generates forecast values.
6. The backend returns the prediction results.
7. Flutter displays the forecast.

**Implementation note:** The exact behavior of the selected forecast date and the strategy for predictions beyond the dataset must be verified from the final implementation.

---

## 6. API Documentation

The API routes should be documented using the actual definitions in `backend/main.py`.

| API Function           | HTTP Method    | Endpoint  |
| ---------------------- | -------------- | --------- |
| Historical consumption | To verify      | To verify |
| LSTM prediction        | To verify      | To verify |
| Backend health check   | If implemented | To verify |

For each route, record:

- HTTP method
- Endpoint path
- Required parameters
- Sample request
- Sample response
- Error responses

This helps developers understand how the Flutter frontend and Python backend communicate.

---

## 7. Development Setup

### Python Backend

Navigate to the backend directory:

```bash
cd backend
```

Create a virtual environment:

```bash
python3 -m venv .venv
```

Activate it on macOS or Linux:

```bash
source .venv/bin/activate
```

Install dependencies:

```bash
python -m pip install -r requirements.txt
```

Start the backend using the configured application startup command.

**Backend startup command:** To verify from `main.py`.

### Flutter Frontend

From the project root:

```bash
flutter pub get
```

Run the application:

```bash
flutter run
```

For Flutter web:

```bash
flutter run -d chrome
```

The application must be configured to communicate with a reachable backend address.

For Android emulators, iOS simulators, physical devices, and web browsers, backend networking may require different host configuration.

---

## 8. Error Handling

The application should handle situations such as:

- Backend unavailable
- Network connection failure
- Invalid or unsupported requests
- Historical date outside the available dataset
- Missing trained model artifacts
- Invalid prediction input
- Unexpected backend responses

Expected error messages and recovery behavior should be verified during final integration testing.

---

## 9. Historical Data and Forecasting

EcoPulse distinguishes between historical readings and predicted consumption.

### Historical Data

Historical readings represent available measurements from the UCI dataset.

The dataset does not contain actual measurements for dates beyond November 2010.

### Predicted Data

Future values are generated using the trained LSTM model.

Predictions are estimates derived from historical patterns and the inference implementation.

The application should not label predicted values as actual observed electricity consumption.

---

## 10. Limitations and Future Improvements

Current architectural limitations include:

- Dependence on historical data
- No automatic live smart-meter integration
- Forecast uncertainty
- Requirement for the Python backend to be running and reachable
- Dependence on available model and preprocessing artifacts

Potential improvements include:

- Cloud backend deployment
- Real-time data integration
- API authentication where appropriate
- Automated integration testing
- Better error handling and response validation
- Model monitoring and retraining

---

## 11. Conclusion

The EcoPulse backend integration connects Flutter application features with Python-based historical electricity processing and LSTM forecasting.

This separation allows the frontend to focus on user experience while the backend handles data preparation and machine learning inference.
