
from fastapi import FastAPI

# Initialize the FastAPI application
app = FastAPI(
    title="Smart Household Analyzer API",
    description="Backend API for electricity consumption predictions",
    version="1.0.0"
)

# Basic endpoint to check whether the API is running
@app.get("/")
def home():
    return {
        "message": "Smart Household Analyzer API is running"
    }
