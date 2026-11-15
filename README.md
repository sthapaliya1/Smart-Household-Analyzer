# 🌿 EcoPulse — Smart Household Energy Analyzer

**Smarter Energy. Better Living.**

EcoPulse is a cross-platform household energy analysis and forecasting application developed using **Flutter, Dart, Python, and PyTorch**.

The application helps users understand household electricity consumption through historical energy analysis, interactive data visualization, and machine learning-based energy forecasting.

EcoPulse integrates a **Long Short-Term Memory (LSTM)** neural network with a Flutter mobile application through a Python backend, allowing users to explore historical electricity readings and generate consumption forecasts over multiple time horizons.

The project combines software development, machine learning, data processing, and Firebase Authentication to demonstrate an integrated smart household energy analysis system.

---

## ✨ Key Features

### 🔐 1. Firebase Authentication

- User registration using email and password
- Secure sign-in and sign-out functionality
- Input validation and authentication error handling
- Authentication state management using Firebase
- Automatic navigation based on authentication state

### 🏠 2. Energy Dashboard

- Centralized overview of household electricity information
- Interactive energy consumption visualizations
- Navigation between historical data, energy breakdown, and prediction features
- Responsive Flutter interface designed for accessible energy analysis

### ⚡ 3. Energy Breakdown

- Visual representation of household electricity consumption
- Energy-related categories, including kitchen, laundry, HVAC, lighting, and other usage
- Graphical presentation of energy information to support consumption analysis

**Note:** Category-specific values should be distinguished from directly measured data. The UCI dataset contains three sub-metered measurements, but it does not individually measure every appliance or usage category shown in the interface.

### 📊 4. Historical Energy Usage

EcoPulse integrates historical household electricity measurements into the application.

Users can explore energy consumption across four selectable time ranges:

- **1 Hour**
- **24 Hours**
- **7 Days**
- **30 Days**

Features include:

- Interactive electricity consumption charts
- Historical consumption trends
- Average, minimum, and maximum consumption statistics
- Date-based exploration of historical readings
- Integration with Python-based historical data processing
- Access to historical electricity data from the project's processed dataset

Historical data is handled through the Python backend, including the `historical_data.py` module.

### 🤖 5. LSTM Energy Prediction

EcoPulse incorporates an LSTM neural network trained to model temporal patterns in household electricity consumption.

The prediction functionality supports four forecast horizons:

| Prediction Horizon | Description |
|---|---|
| 1 Hour | Short-term electricity consumption forecast |
| 24 Hours | Next-day electricity consumption forecast |
| 7 Days | Weekly electricity consumption forecast |
| 30 Days | Monthly electricity consumption forecast |

Prediction functionality includes:

- Python-based LSTM inference
- Model-generated electricity consumption estimates
- Integration between the Flutter prediction screen and backend
- Visualization of predicted energy consumption
- Multiple selectable forecasting horizons

**Important:** Predictions are estimates generated from historical patterns rather than actual future electricity readings. Forecast reliability varies across horizons.

---

## 🛠️ Technology Stack

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform application development |
| Dart | Frontend interface and application logic |
| Firebase Authentication | User authentication and account management |
| Python | Backend logic and machine learning integration |
| PyTorch | LSTM model implementation and training |
| Pandas | Dataset preprocessing and historical data processing |
| NumPy | Numerical operations |
| Scikit-learn | Data normalization and model evaluation |
| Matplotlib | Model training and evaluation visualization |
| fl_chart | Interactive Flutter data visualization |
| Jupyter Notebook | Machine learning development and experimentation |
| Git and GitHub | Version control and collaboration |
| VS Code | Development environment |

---

## 📂 Project Structure

The main project components include:

```text
Smart-Household-Analyzer/
│
├── backend/
│   ├── main.py
│   ├── predictor.py
│   ├── historical_data.py
│   ├── requirements.txt
│   └── models/
│       └── hourly_consumption.csv
│
├── lib/
│   ├── main.dart
│   ├── firebase_options.dart
│   │
│   ├── controller/
│   ├── model/
│   │
│   ├── services/
│   │
│   └── view/
│       ├── startdispatcher.dart
│       ├── signin_screen.dart
│       ├── createaccount_screen.dart
│       ├── welcomescreen.dart
│       ├── dashboardscreen.dart
│       ├── energybreakdownscreen.dart
│       ├── usagehistoryscreen.dart
│       └── predictionscreen.dart
│
├── android/
├── ios/
├── web/
├── macos/
├── windows/
│
├── pubspec.yaml
├── pubspec.lock
└── README.md
```

Additional model artifacts, services, and notebook files depend on the checked-in project structure.

### Important Application Components

| Component | Responsibility |
|---|---|
| `backend/main.py` | Backend application and request handling |
| `backend/predictor.py` | LSTM prediction functionality |
| `backend/historical_data.py` | Historical electricity data handling |
| `backend/models/` | Data and model-related resources |
| `lib/services/` | Flutter-to-backend communication |
| `lib/view/predictionscreen.dart` | Prediction interface |
| `lib/view/usagehistoryscreen.dart` | Historical data visualization |
| `lib/view/dashboardscreen.dart` | Main energy dashboard |
| `lib/view/energybreakdownscreen.dart` | Energy breakdown visualization |

---

## 📈 Dataset

EcoPulse uses the **Individual Household Electric Power Consumption** dataset provided by the UCI Machine Learning Repository.

### Dataset Information

| Property | Description |
|---|---|
| Source | UCI Machine Learning Repository |
| Collection period | December 2006 – November 2010 |
| Original frequency | Minute-level measurements |
| Domain | Household electricity consumption |
| Primary prediction target | Global Active Power |
| Target unit | Kilowatts (kW) |
| Model data frequency | Hourly |

### Important Dataset Attributes

| Attribute | Description |
|---|---|
| Global Active Power | Household active power consumption (kW) |
| Global Reactive Power | Household reactive power consumption (kvar) |
| Voltage | Voltage measurements (V) |
| Global Intensity | Household current intensity (A) |
| Sub-metering 1 | Kitchen-related sub-metered energy |
| Sub-metering 2 | Laundry-related sub-metered energy |
| Sub-metering 3 | Water-heater and air-conditioning-related sub-metered energy |

**Dataset source:** [UCI Household Electric Power Consumption](https://archive.ics.uci.edu/dataset/235/individual+household+electric+power+consumption)

---

## 🧹 Data Preprocessing

Before training the LSTM, the historical dataset undergoes preprocessing to improve consistency and support time-series learning.

### Preprocessing Pipeline

1. Load the original electricity consumption dataset.
2. Combine the date and time columns into a datetime representation.
3. Convert electricity readings into numerical values.
4. Identify missing and invalid observations.
5. Resample the original minute-level measurements into hourly observations.
6. Identify hourly intervals containing insufficient valid readings.
7. Prepare a chronologically ordered dataset for model development.
8. Create temporal features representing hourly and weekly patterns.
9. Split the data chronologically into training, validation, and testing sets.
10. Normalize numerical input features using training-data statistics.
11. Generate sequential input windows for LSTM training.

### Cyclical Time Features

The model development process incorporates cyclical representations of time.

For example:

- Hour of day
- Day of week
- Hour sine and cosine
- Day-of-week sine and cosine

Cyclical encoding helps represent the continuous relationship between time values such as 23:00 and 00:00.

---

## 🧠 LSTM Model Architecture

EcoPulse uses a Long Short-Term Memory neural network implemented in PyTorch.

LSTMs are designed to process sequential information and can learn temporal dependencies in time-series observations.

### Model Configuration

The developed model includes:

- LSTM-based sequential processing
- Hidden-state representation of historical electricity patterns
- Two stacked LSTM layers
- Hidden size of 64 units
- A fully connected output layer
- Mean Squared Error (MSE) loss
- Adam optimizer

### Training Strategy

The machine learning development process includes:

- Chronological training, validation, and testing splits
- Min-max normalization
- Sliding-window sequence generation
- Training and validation loss monitoring
- Hyperparameter experimentation
- Early stopping based on validation performance
- Selection of the best-performing model checkpoint

The tuned training configuration explored a learning rate of `0.0005`, a maximum of 100 epochs, and early-stopping patience of 10 epochs.

Actual stopping time depends on validation performance.

---

## 📊 Model Evaluation

The model is evaluated using multiple regression metrics.

| Metric | Description |
|---|---|
| MAE | Mean absolute prediction error |
| RMSE | Root mean squared prediction error |
| MAPE | Mean absolute percentage error |
| R² | Proportion of target variance explained by the model |
| Within ±0.5 kW | Percentage of evaluated predictions within 0.5 kW of actual readings |

Forecasts are evaluated across the supported prediction horizons.

Evaluation results should be interpreted in relation to the prediction horizon, selected test samples, and evaluation procedure.

The final validated results should be reported here using the saved model checkpoint and its held-out test set.

---

## 🔗 Flutter and Python Backend Integration

EcoPulse separates the user interface from the machine learning and historical data processing logic.

### Architecture

```text
            Flutter Application
                    |
                    v
             Flutter Services
                    |
                    v
               Python Backend
                    |
          +---------+---------+
          |                   |
          v                   v
  Historical Data        LSTM Predictor
  Processing             PyTorch Model
          |                   |
          v                   v
  Historical Readings    Forecast Values
          |                   |
          +---------+---------+
                    |
                    v
             Flutter Interface
                    |
                    v
      Charts and Energy Statistics
```

### Backend Components

**Historical Data Module**

The historical data module processes and retrieves historical electricity readings used by the Flutter application.

**Prediction Module**

The prediction module loads the required forecasting resources and generates LSTM-based electricity consumption estimates.

**Flutter Services**

The service layer connects Flutter screens to backend functionality and processes returned information for display.

### Historical Data vs Future Predictions

EcoPulse distinguishes two types of energy information.

**Historical readings** are derived from the available dataset. Dates outside the historical coverage do not have actual observed measurements in that dataset.

**Future predictions** are model-generated estimates. They should not be interpreted as recorded household electricity consumption.

---

## 🚀 Getting Started

### Prerequisites

- Flutter SDK and Dart
- Python
- Git
- Visual Studio Code or Android Studio
- A supported Flutter device or emulator
- Access to the authorized Firebase project
- Required model artifacts and historical data resources

### 1. Clone the Repository

```bash
git clone https://github.com/sthapaliya1/Smart-Household-Analyzer.git
```

### 2. Navigate to the Project

```bash
cd Smart-Household-Analyzer
```

### 3. Install Flutter Dependencies

```bash
flutter pub get
```

### 4. Set Up the Python Backend

Navigate to the backend directory:

```bash
cd backend
```

Create a Python virtual environment:

```bash
python3 -m venv .venv
```

Activate it on macOS or Linux:

```bash
source .venv/bin/activate
```

Install the backend dependencies:

```bash
python -m pip install -r requirements.txt
```

Start the backend using the command appropriate to the API framework and application entry point configured in `backend/main.py`.

Ensure the trained model and required historical data files are available in their expected locations.

### 5. Configure Firebase

Configure Firebase for the application using the authorized team project.

If FlutterFire configuration is required:

```bash
flutterfire configure
```

Ensure the Email/Password authentication provider is enabled in the Firebase Console.

### 6. Run the Flutter Application

Return to the project root:

```bash
cd ..
```

For a connected device:

```bash
flutter run
```

For Flutter web:

```bash
flutter run -d chrome
```

Make sure the backend is accessible from the selected device or emulator.

**Configuration note:** Backend address, port, API routes, and the exact backend startup command must match the project's actual configuration. A localhost address on a physical mobile device generally refers to that device, not the development computer.

---

## 🔄 Application Workflow

```text
Launch EcoPulse
       |
       v
Firebase Authentication
       |
       v
Energy Dashboard
       |
       +----------------------+
       |                      |
       v                      v
Usage History          Energy Prediction
       |                      |
       v                      v
Historical Data         Forecast Request
       |                      |
       v                      v
Python Backend          Python Backend
       |                      |
       v                      v
Historical Dataset       LSTM Model
       |                      |
       v                      v
Consumption Charts      Predicted Values
```

Users can explore available historical data and access forecasting functionality through the application's navigation interface.

---

## ⚠️ Limitations

### 1. Historical Dataset Coverage

The dataset covers December 2006 through November 2010.

Actual historical readings outside this period are unavailable unless additional data sources are integrated.

### 2. Forecast Uncertainty

LSTM predictions are estimates derived from learned historical patterns.

Prediction errors may increase for longer forecasting horizons, especially when predicting beyond the conditions represented in the training dataset.

### 3. No Live Smart-Meter Integration

The current project uses a historical household electricity dataset instead of automatically collecting live electricity measurements.

### 4. Household Generalization

The model is trained using a particular household's historical electricity data.

Performance on other households may differ because consumption patterns are affected by occupancy, appliances, seasonality, and other conditions.

### 5. Energy Breakdown Interpretation

Not every category displayed by the user interface corresponds to an independently measured appliance-level signal.

---

## 🗺️ Development Roadmap

### Completed Development

- [x] Create the Flutter application
- [x] Develop the authentication interface and Firebase integration
- [x] Implement the energy dashboard
- [x] Implement energy breakdown visualization
- [x] Develop the usage history interface
- [x] Integrate historical electricity data handling
- [x] Implement dataset preprocessing
- [x] Develop and train the LSTM model
- [x] Add cyclical time features
- [x] Perform model evaluation and hyperparameter experiments
- [x] Implement Python prediction functionality
- [x] Integrate Flutter with Python backend components
- [x] Implement multi-horizon prediction support
- [x] Merge the integration work into the main GitHub branch

### Final Verification and Documentation

- [ ] Verify end-to-end Firebase authentication
- [ ] Run final backend and Flutter integration tests
- [ ] Confirm final model evaluation results
- [ ] Document exact API endpoints and configuration
- [ ] Add application screenshots
- [ ] Complete final project demonstration

### Future Improvements

- [ ] Integrate real-time electricity data
- [ ] Improve longer-horizon forecasting
- [ ] Add more contextual and temporal features
- [ ] Support multiple household data sources
- [ ] Improve automated testing and error handling
- [ ] Support periodic model retraining

---

## 🤝 Team Collaboration

EcoPulse is developed as a collaborative academic software project.

GitHub is used for version control, feature development, and integration.

### Recommended Workflow

1. Clone the repository.
2. Pull the latest changes from `main`.
3. Create a feature branch.
4. Implement and test the changes.
5. Commit and push the branch.
6. Merge the changes into `main` after review.

Example:

```bash
git switch main
git pull origin main
git switch -c feature/your-feature
```

After development:

```bash
git add .
git commit -m "Describe completed changes"
git push -u origin feature/your-feature
```

---

## 🎯 Project Objectives

EcoPulse aims to:

- Provide an accessible household electricity analysis interface.
- Help users understand historical electricity consumption.
- Visualize consumption trends and relevant energy statistics.
- Apply machine learning to electricity consumption forecasting.
- Demonstrate integration between Flutter and a Python-based machine learning backend.
- Encourage more informed energy management decisions.

---

## 📌 Project Status

**Status: Integrated Prototype — Final Verification and Documentation**

The project includes Flutter application functionality, Firebase Authentication integration code, historical electricity data processing, LSTM model development, and Python backend integration.

The remaining work focuses on validating the completed application, documenting final results, and preparing the academic project demonstration.

This project is developed as part of a university Mobile Apps Programming course.

---

## 📄 License

No open-source license has been specified. Reuse and distribution remain subject to the repository owner's permissions.

---

### 🌿 EcoPulse

**Smarter Energy. Better Living.**

*Making household energy information easier to understand through mobile technology, data visualization, and machine learning.*
