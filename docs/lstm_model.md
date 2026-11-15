# LSTM Model — Training and Evaluation

## 1. Overview

EcoPulse uses a Long Short-Term Memory (LSTM) neural network to forecast household electricity consumption from historical time-series data.

The model is developed using Python and PyTorch and integrated into the EcoPulse Flutter application through a Python backend.

### Objectives

- Analyze historical electricity consumption patterns.
- Train an LSTM neural network to predict household active power consumption.
- Evaluate predictions across different forecasting horizons.
- Integrate the trained model into the Flutter application.

## 2. Dataset

**Dataset:** Individual Household Electric Power Consumption

**Source:** [UCI Machine Learning Repository](https://archive.ics.uci.edu/dataset/235/individual+household+electric+power+consumption)

| Property           | Description                   |
| ------------------ | ----------------------------- |
| Collection period  | December 2006 – November 2010 |
| Original frequency | One-minute readings           |
| Model frequency    | Hourly                        |
| Prediction target  | Global_active_power           |
| Target unit        | Kilowatts (kW)                |

The original dataset contains household electricity measurements, including active power, reactive power, voltage, current, and sub-metering measurements.

## 3. Data Preprocessing

The dataset undergoes several preprocessing steps before model training.

### 3.1 Data Loading and Exploration

The dataset is loaded using Pandas.

Exploratory Data Analysis (EDA) is performed to examine:

- Dataset shape and data types
- Summary statistics
- Missing observations
- Electricity consumption patterns

### 3.2 Datetime Processing

The original `Date` and `Time` columns are combined into a single datetime column.

The dataset is arranged chronologically to preserve time-series order.

### 3.3 Handling Missing Values

The original dataset contains missing electricity measurements.

Invalid entries are converted into missing values.

Hourly intervals are checked for sufficient valid readings.

A minimum threshold of 45 valid minute-level readings per hour was used during data preparation.

Hours that fail this reliability threshold are flagged as unreliable.

### 3.4 Hourly Resampling

Minute-level electricity readings are resampled to hourly intervals using the mean.

The primary target remains `Global_active_power`, measured in kW.

Hourly mean power represents average power during the interval, not energy consumed in kWh.

### 3.5 Cyclical Time Encoding

Additional temporal features were introduced to represent recurring time patterns.

These include:

- Hour of day
- Day of week
- Hour sine and cosine
- Day-of-week sine and cosine

Example:

\[
Hour\_{sin}=\sin\left(\frac{2\pi \times Hour}{24}\right)
\]

\[
Hour\_{cos}=\cos\left(\frac{2\pi \times Hour}{24}\right)
\]

This allows the model to represent the cyclical relationship between hours such as 23:00 and 00:00.

### 3.6 Data Splitting

The dataset is divided chronologically into:

1. Training set
2. Validation set
3. Testing set

Chronological splitting helps prevent future observations from leaking into model training.

**Final split percentages:** To be confirmed from the training notebook.

### 3.7 Normalization

MinMaxScaler from Scikit-learn is used to scale numerical input data.

Scaling parameters are fitted using the training data to reduce the risk of data leakage.

Predicted target values are converted back into the original kW scale for interpretation.

### 3.8 Sequence Generation

Sliding windows are used to create sequential inputs for the LSTM.

Each input contains a sequence of past observations, with the target representing a future electricity consumption value.

**Final input sequence length:** To be confirmed from the training notebook.

---

## 4. LSTM Model Architecture

The model is implemented using PyTorch.

The developed architecture uses:

| Parameter             | Configuration                |
| --------------------- | ---------------------------- |
| Model type            | LSTM                         |
| Hidden size           | 64                           |
| Number of LSTM layers | 2                            |
| Batch first           | True                         |
| Output layer          | Fully connected linear layer |
| Loss function         | Mean Squared Error           |
| Optimizer             | Adam                         |

The LSTM processes historical sequences and learns representations of temporal consumption patterns.

The final hidden representation is passed through a fully connected layer to generate a prediction.

**Note:** The final model input dimension must be verified against the saved training code, particularly after cyclical feature engineering.

---

## 5. Model Training

The LSTM is trained using supervised learning.

During training:

1. Input sequences are passed through the model.
2. Predictions are compared with actual target values.
3. Mean Squared Error is calculated.
4. Backpropagation updates model parameters using Adam.
5. Validation loss is monitored after each epoch.

### Training Configuration

| Hyperparameter          | Tuned configuration |
| ----------------------- | ------------------- |
| Learning rate           | 0.0005              |
| Maximum epochs          | 100                 |
| Early stopping patience | 10                  |
| Hidden size             | 64                  |
| LSTM layers             | 2                   |
| Optimizer               | Adam                |
| Loss function           | MSE                 |

### Early Stopping

Early stopping monitors validation loss and interrupts training when performance no longer improves for a specified number of epochs.

The best-performing model parameters are retained for evaluation and inference.

---

## 6. Model Evaluation

The following metrics are used to evaluate forecasting performance.

**Mean Absolute Error (MAE)**

Measures average absolute prediction error in kW.

**Root Mean Squared Error (RMSE)**

Measures prediction error while giving greater weight to large errors.

**Mean Absolute Percentage Error (MAPE)**

Measures percentage error relative to actual values. It can become unstable when actual consumption is close to zero.

**Coefficient of Determination (R²)**

Measures how well the model explains variation in the target readings.

**Predictions Within ±0.5 kW**

Measures the proportion of predictions with an absolute error no greater than 0.5 kW.

### Forecasting Horizons

- 1 Hour
- 24 Hours
- 7 Days
- 30 Days

The model was evaluated using multiple forecasting windows and compared during hyperparameter experiments.

Final held-out test results should be recorded in `testing_results.md`.

---

## 7. Hyperparameter Tuning

Experiments were conducted to improve forecasting performance.

Modifications included:

- Introducing cyclical time features
- Adjusting the optimizer learning rate
- Increasing the maximum training epochs
- Applying early stopping
- Monitoring training and validation loss
- Comparing performance across prediction horizons

The learning rate was tuned from 0.0001 to 0.0005 during development.

The tuned experiments showed improvements in several longer-horizon evaluation metrics.

Results should be interpreted relative to the same evaluation protocol.

---

## 8. Model Integration

The trained model is used by the Python backend to provide forecasts to the Flutter application.

The backend is responsible for preparing model inputs, generating predictions, and returning forecast data.

The Flutter prediction screen displays the returned information to the user.

Integration details are documented in `backend_integration.md`.

---

## 9. Limitations

- The training dataset represents historical measurements from a single household.
- The original dataset ends in November 2010.
- Future forecasts are estimates and are not actual observations.
- Longer forecasting horizons can accumulate errors.
- Predictions for other households may require new data and retraining.
- Reliable forecasts beyond the training period depend on the inference strategy and available inputs.

---

## 10. Future Improvements

- Experiment with additional relevant input features.
- Compare LSTM performance against other forecasting models.
- Improve evaluation on longer forecasting horizons.
- Introduce real-time household electricity readings.
- Retrain using more recent electricity data.
- Improve forecasting reliability and uncertainty reporting.

---

## 11. Conclusion

The EcoPulse LSTM development process demonstrates the application of recurrent neural networks to household electricity consumption forecasting.

The project combines historical data processing, temporal feature engineering, model training, evaluation, and integration with a Flutter application.
