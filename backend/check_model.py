"""Sanity check: load the checkpoint and scaler and run one prediction.

The model is built from the checkpoint's own saved config (hidden size,
layers, ...), so this keeps working after the notebook is retrained with a
different architecture.
"""

import numpy as np
import pandas as pd

from forecaster import MODEL_PATH, SCALER_PATH, forecast_consumption, load_bundle

bundle = load_bundle(MODEL_PATH, SCALER_PATH)
print("Checkpoint loaded:", MODEL_PATH.name)
print("Checkpoint config:", bundle.config)
print("LSTM weights loaded:", bundle.model)
print("Scaler loaded:", type(bundle.scaler).__name__,
      "range", bundle.scaler.data_min_[0], "-", bundle.scaler.data_max_[0], "kW")

# A flat 1 kW history is enough to prove the model runs end to end.
history = np.full(bundle.sequence_length, 1.0)
prediction = forecast_consumption(bundle, history, 1, pd.Timestamp("2010-01-01 23:00"))
print(f"Next-hour prediction for a flat 1 kW history: {prediction[0]:.4f} kW")
