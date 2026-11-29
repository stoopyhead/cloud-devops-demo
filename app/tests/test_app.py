from app import app


def client():
    app.config["TESTING"] = True
    return app.test_client()


def test_index_returns_service_info():
    res = client().get("/")
    assert res.status_code == 200
    body = res.get_json()
    assert body["service"] == "cloud-devops-demo"
    assert "pod" in body


def test_healthz():
    res = client().get("/healthz")
    assert res.status_code == 200
    assert res.get_json() == {"status": "ok"}


def test_readyz():
    res = client().get("/readyz")
    assert res.status_code == 200
    assert res.get_json()["status"] == "ready"
