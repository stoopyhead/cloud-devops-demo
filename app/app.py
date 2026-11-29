"""Small HTTP service used to demonstrate the build → ship → run pipeline."""
import os
import socket
import time

from flask import Flask, jsonify

app = Flask(__name__)
START_TIME = time.time()
VERSION = os.getenv("APP_VERSION", "dev")


@app.get("/")
def index():
    return jsonify(
        service="cloud-devops-demo",
        version=VERSION,
        pod=socket.gethostname(),
        message="Deployed with Terraform, Docker, Kubernetes and GitHub Actions",
    )


@app.get("/healthz")
def healthz():
    """Liveness probe: the process is up."""
    return jsonify(status="ok")


@app.get("/readyz")
def readyz():
    """Readiness probe: the app is ready to take traffic."""
    return jsonify(status="ready", uptime_seconds=round(time.time() - START_TIME, 1))


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=int(os.getenv("PORT", "8080")))
