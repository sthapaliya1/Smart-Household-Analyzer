import sys
from pathlib import Path

import pytest

BACKEND_DIR = Path(__file__).resolve().parents[1]
if str(BACKEND_DIR) not in sys.path:
    sys.path.insert(0, str(BACKEND_DIR))

# A date in the unseen test split with complete history and 30 days of actuals.
TEST_DATE = "2010-10-01"


@pytest.fixture(scope="session")
def client():
    from fastapi.testclient import TestClient

    import main

    with TestClient(main.app) as test_client:
        yield test_client


@pytest.fixture(scope="session")
def bundle():
    from forecaster import load_bundle

    return load_bundle()


@pytest.fixture(scope="session")
def data():
    from forecaster import HourlyData

    return HourlyData()
