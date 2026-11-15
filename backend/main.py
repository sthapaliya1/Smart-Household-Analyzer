
from datetime import date
from typing import List

from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel

from predictor import predict_consumption

from historical_data import (
    get_daily_summary,
    get_daily_history,
    get_prediction_history,
)


# Initialize FastAPI
app = FastAPI(
    title="Smart Household Analyzer API",
    description="Electricity analytics and LSTM predictions",
    version="1.0.0",
)


# Allow Flutter Web to access FastAPI locally
app.add_middleware(
    CORSMiddleware,
    allow_origin_regex=r"http://(localhost|127\.0\.0\.1):[0-9]+",
    allow_credentials=False,
    allow_methods=["GET", "POST"],
    allow_headers=["Content-Type"],
)


# LSTM prediction request structure
class PredictionRequest(BaseModel):
    history: List[float]
    last_timestamp: str
    duration: str


# Check server status
@app.get("/")
def home():
    return {
        "message": "Smart Household Analyzer API is running"
    }


# Generate LSTM predictions
@app.post("/predict")
def predict(request: PredictionRequest):
    try:
        predictions = predict_consumption(
            history=request.history,
            last_timestamp=request.last_timestamp,
            duration=request.duration,
        )

        return {
            "duration": request.duration,
            "predictions_kw": predictions,
            "total_energy_kwh": sum(predictions),
        }

    except ValueError as error:
        raise HTTPException(
            status_code=400,
            detail=str(error),
        )


# Retrieve dashboard measurements for one day
@app.get("/history/day")
def history_day(date: date):
    try:
        return get_daily_summary(date)

    except ValueError as error:
        raise HTTPException(
            status_code=400,
            detail=str(error),
        )


# Retrieve historical usage for a date range
@app.get("/history/daily")
def history_daily(
    start_date: date,
    end_date: date,
):
    try:
        return get_daily_history(
            start_date=start_date,
            end_date=end_date,
        )

    except ValueError as error:
        raise HTTPException(
            status_code=400,
            detail=str(error),
        )


# Retrieve the 24 historical readings needed by LSTM
@app.get("/history/prediction-input")
def history_prediction_input(date: date):
    try:
        return get_prediction_history(date)

    except ValueError as error:
        raise HTTPException(
            status_code=400,
            detail=str(error),
        )
