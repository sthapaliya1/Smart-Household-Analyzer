import math

import pytest

from conftest import TEST_DATE


def test_root(client):
    assert client.get("/").json() == {"message": "Smart Household Analyzer API is running"}


def test_health_reports_model_config_and_data(client):
    body = client.get("/health").json()
    assert body["status"] == "ok"
    assert body["model"]["input_size"] == 5
    assert body["model"]["sequence_length"] == 24
    assert body["model"]["feature_encoding"] == "cyclical"
    assert body["data"]["start"] == "2006-12-16T17:00:00"
    assert body["data"]["end"] == "2010-11-26T21:00:00"
    assert body["data"]["hours"] == 34589
    assert body["data"]["missing_hours"] == 438
    assert {k: v["hours"] for k, v in body["data"]["splits"].items()} == {
        "train": 24212, "validation": 5188, "test": 5189,
    }
    assert body["forecast"]["first_date"] == "2006-12-18"
    assert body["forecast"]["last_date"] == "2010-11-26"


@pytest.mark.parametrize("horizon", [1, 24, 168, 720])
def test_forecast_shape_and_values(client, horizon):
    response = client.get("/forecast", params={"date": TEST_DATE, "horizon_hours": horizon})
    assert response.status_code == 200, response.text
    body = response.json()

    assert body["horizon_hours"] == horizon
    assert body["data_split"] == "test"
    assert len(body["history"]) == 24
    assert body["history"][-1]["time"] == "2010-09-30T23:00:00"
    assert len(body["forecast"]) == horizon
    assert body["forecast"][0]["time"] == "2010-10-01T00:00:00"

    predicted = [p["predicted_kw"] for p in body["forecast"]]
    assert all(math.isfinite(v) and v >= 0 for v in predicted)
    assert all(p["actual_kw"] is not None for p in body["forecast"])

    summary = body["summary"]
    assert summary["hours"] == horizon
    assert summary["total_kwh"] == pytest.approx(sum(predicted), abs=0.01)
    assert summary["average_kw"] == pytest.approx(sum(predicted) / horizon, abs=0.001)
    assert summary["peak_kw"] == pytest.approx(max(predicted), abs=1e-4)

    accuracy = body["accuracy"]
    assert accuracy["hours_compared"] == horizon
    assert 0 <= accuracy["mae_kw"] <= accuracy["rmse_kw"]
    assert 0 <= accuracy["within_0_5_kw_pct"] <= 100


def test_longer_forecast_extends_shorter_one(client):
    """Recursive forecasts are deterministic, so 24 h is a prefix of 168 h."""
    day = client.get("/forecast", params={"date": TEST_DATE, "horizon_hours": 24}).json()
    week = client.get("/forecast", params={"date": TEST_DATE, "horizon_hours": 168}).json()
    assert [p["predicted_kw"] for p in week["forecast"][:24]] == [p["predicted_kw"] for p in day["forecast"]]


def test_forecast_past_end_of_data_only_compares_known_hours(client, data):
    import numpy as np

    body = client.get("/forecast", params={"date": "2010-11-26", "horizon_hours": 168}).json()
    actual = [p["actual_kw"] for p in body["forecast"]]
    # The dataset ends at 2010-11-26 21:00: nothing after hour 22 has an actual.
    assert all(a is None for a in actual[22:])
    known = int(np.isfinite(data.values[data.position("2010-11-26"):]).sum())
    assert sum(a is not None for a in actual) == known
    assert body["accuracy"]["hours_compared"] == known


def test_accuracy_is_null_without_actuals():
    import numpy as np

    import main

    # /forecast always has some actuals inside the dataset range, so check the
    # helper directly for the "no actuals" case.
    assert main._accuracy(np.ones(3), np.full(3, np.nan)) is None


def test_split_labels(client):
    assert client.get("/forecast", params={"date": "2008-01-15"}).json()["data_split"] == "train"
    assert client.get("/forecast", params={"date": "2010-02-15"}).json()["data_split"] == "validation"


def test_short_gap_is_interpolated(client, data):
    # Find a date whose previous 24 hours have a 1-3 hour gap.
    import numpy as np
    import pandas as pd

    for day in pd.date_range("2006-12-18", "2010-11-26", freq="D"):
        origin = data.position(day)
        window = np.isnan(data.values[origin - 24:origin])
        if 0 < window.sum() <= 3:
            break
    else:
        pytest.skip("no date with a short history gap")

    body = client.get("/forecast", params={"date": day.date().isoformat()}).json()
    assert "detail" not in body, body
    flags = [h["interpolated"] for h in body["history"]]
    assert sum(flags) == int(window.sum())
    assert all(math.isfinite(h["kw"]) for h in body["history"])


def test_long_gap_returns_422(client, data):
    import numpy as np
    import pandas as pd

    for day in pd.date_range("2006-12-18", "2010-11-26", freq="D"):
        origin = data.position(day)
        if np.isnan(data.values[origin - 24:origin]).sum() > 6:
            break
    else:
        pytest.skip("no date with a long history gap")
    response = client.get("/forecast", params={"date": day.date().isoformat()})
    assert response.status_code == 422
    assert "gap" in response.json()["detail"]


@pytest.mark.parametrize(
    "params",
    [
        {"date": TEST_DATE, "horizon_hours": 0},
        {"date": TEST_DATE, "horizon_hours": 721},
        {"date": "2006-12-17"},
        {"date": "2010-11-27"},
        {"date": "not-a-date"},
        {},
    ],
)
def test_forecast_validation_errors(client, params):
    assert client.get("/forecast", params=params).status_code == 422


def test_predict_matches_forecast_endpoint(client):
    forecast = client.get("/forecast", params={"date": TEST_DATE, "horizon_hours": 24}).json()
    response = client.post("/predict", json={
        "history": [h["kw"] for h in forecast["history"]],
        "last_timestamp": forecast["history"][-1]["time"],
        "horizon_hours": 24,
    })
    assert response.status_code == 200, response.text
    body = response.json()
    assert [p["time"] for p in body["forecast"]] == [p["time"] for p in forecast["forecast"]]
    for a, b in zip(body["forecast"], forecast["forecast"]):
        assert a["predicted_kw"] == pytest.approx(b["predicted_kw"], abs=1e-3)
        assert a["actual_kw"] is None
    assert body["summary"]["hours"] == 24


@pytest.mark.parametrize(
    "payload",
    [
        {"history": [1.0] * 23, "last_timestamp": "2010-01-01T23:00:00"},
        {"history": [1.0] * 24, "last_timestamp": "2010-01-01T23:00:00", "horizon_hours": 0},
        {"history": [1.0] * 24, "last_timestamp": "2010-01-01T23:00:00", "horizon_hours": 721},
        {"history": [-1.0] + [1.0] * 23, "last_timestamp": "2010-01-01T23:00:00"},
        {"history": [1.0] * 24, "last_timestamp": "yesterday"},
    ],
)
def test_predict_validation_errors(client, payload):
    assert client.post("/predict", json=payload).status_code == 422


def test_cors_allows_local_web_app(client):
    response = client.get("/health", headers={"Origin": "http://localhost:8080"})
    assert response.headers.get("access-control-allow-origin") in ("*", "http://localhost:8080")
