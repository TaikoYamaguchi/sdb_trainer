import contextlib
import io
import json
import sys

from app.db.session import engine
from fastapi.testclient import TestClient
from app.main import app

with contextlib.redirect_stdout(io.StringIO()), TestClient(app) as client:
    if sys.argv[1] == "populated":
        original = client.get("/api/workout/first@example.invalid")
        assert original.status_code == 200 and original.json()["routinedatas"][0]["sets"] == [3, 2]
        history = client.get("/api/history/first@example.invalid")
        assert history.status_code == 200 and "first@example.invalid" in history.text, history.text
    payload = {"id": 0, "user_email": "second@example.invalid", "routinedatas": [{"운동": [2, 1]}]}
    response = client.post("/api/workoutcreate", json=payload)
    assert response.status_code == 200, response.text
    payload["id"] = response.json()["id"]
    assert client.get("/api/workout/second@example.invalid").json()["routinedatas"] == payload["routinedatas"]
    payload["routinedatas"] = [{"운동": [4, 5]}]
    assert client.put("/api/workout", json=payload).json() == payload
    assert client.get("/api/workout/second@example.invalid").json()["routinedatas"] == payload["routinedatas"]
    assert client.delete(f"/api/workout/{payload['id']}").json() == payload
    with engine.connect() as conn:
        assert conn.exec_driver_sql("SELECT count(*) FROM workout WHERE user_email='second@example.invalid'").scalar_one() == 0
print(json.dumps({"CRUD": ["create", "read", "update", "read", "delete", "fresh-session absence"], "id": payload["id"]}))
