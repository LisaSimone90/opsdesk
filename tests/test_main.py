from fastapi.testclient import TestClient
from app.main import app

client = TestClient(app)

def test_root():
    response = client.get("/")
    assert response.status_code == 200
    assert response.json() == {"service": "opsdesk-api", "status": "running"}

def test_health():
    response = client.get("/health")
    assert response.status_code == 200
    assert response.json() == {"status": "healthy"}

def test_healthz():
    response = client.get("/healthz")
    assert response.status_code == 200
    assert response.json() == {"status": "ok", "service": "opsdesk"}

def test_readyz():
    response = client.get("/readyz")
    assert response.status_code == 200

def test_secure_missing_api_key(monkeypatch):
    monkeypatch.setenv("OPSDESK_API_KEY", "test-secret-key")
    response = client.get("/secure")
    assert response.status_code == 401


def test_secure_invalid_api_key(monkeypatch):
    monkeypatch.setenv("OPSDESK_API_KEY", "test-secret-key")
    response = client.get("/secure", headers={"X-API-Key": "wrong-key"})
    assert response.status_code == 401


def test_secure_valid_api_key(monkeypatch):
    monkeypatch.setenv("OPSDESK_API_KEY", "test-secret-key")
    response = client.get("/secure", headers={"X-API-Key": "test-secret-key"})
    assert response.status_code == 200
    assert response.json() == {"status": "authorized", "service": "opsdesk-api"}