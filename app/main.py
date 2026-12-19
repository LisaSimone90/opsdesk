import os
import secrets

from fastapi import Depends, FastAPI, Header, HTTPException, status

app = FastAPI(title="OpsDesk API")

@app.get("/")
def read_root():
    return {"service": "opsdesk-api", "status": "running"}

@app.get("/health")
def health():
    return {"status": "healthy"}

@app.get("/healthz")
def health_check():
    return {"status": "ok", "service": "opsdesk"}

@app.get("/readyz")
def readiness_check():
    return {"ready": True, "database": "local-only"}

def verify_api_key(x_api_key: str | None = Header(default=None)):
    expected_key = os.getenv("OPSDESK_API_KEY")
    if not expected_key:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="Server API key not configured",
        )
    if not x_api_key or not secrets.compare_digest(x_api_key, expected_key):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid or missing API key",
        )


@app.get("/secure", dependencies=[Depends(verify_api_key)])
def secure_status():
    return {"status": "authorized", "service": "opsdesk-api"}

@app.get("/version")
def version():
    return {
        "service": "opsdesk-api",
        "version": os.getenv("APP_VERSION", "dev"),
    }