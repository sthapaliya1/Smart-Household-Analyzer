
from pathlib import Path

import torch
import joblib

from model import LSTMModel


BASE_DIR = Path(__file__).resolve().parent

MODEL_PATH = BASE_DIR / "models" / "lstm_model_cyclical.pth"
SCALER_PATH = BASE_DIR / "models" / "scaler_cyclical.pkl"

# Check files exist
if not MODEL_PATH.is_file():
    raise FileNotFoundError(f"Model not found: {MODEL_PATH}")

if not SCALER_PATH.is_file():
    raise FileNotFoundError(f"Scaler not found: {SCALER_PATH}")

# Load the saved checkpoint
checkpoint = torch.load(
    MODEL_PATH,
    map_location="cpu",
    weights_only=True
)

print("Checkpoint loaded successfully")

# Display saved configuration, if present
if isinstance(checkpoint, dict):
    print("Checkpoint keys:", list(checkpoint.keys()))

# Reconstruct the trained model
model = LSTMModel(
    input_size=5,
    hidden_size=32,
    num_layers=2,
    output_size=1
)

# Retrieve trained weights
if isinstance(checkpoint, dict) and "model_state_dict" in checkpoint:
    state_dict = checkpoint["model_state_dict"]
else:
    state_dict = checkpoint

model.load_state_dict(state_dict)

model.eval()

print("LSTM weights loaded successfully")

# Load fitted data scaler
scaler = joblib.load(SCALER_PATH)

print("Scaler loaded successfully")
print("Scaler type:", type(scaler).__name__)
