# Package-only FastAPI + real schemas; no app import, credentials, DB or pytest.
import ast
import json
from pathlib import Path
from fastapi import FastAPI
from fastapi.exceptions import RequestValidationError
from fastapi.responses import JSONResponse
from fastapi.testclient import TestClient
from app.db.schemas import (
    ExercisesAll,
    UserCreate,
    UserCore,
    WorkoutCreate,
    HistoryBase,
    ManageLikeHistory,
)

app = FastAPI()
code = ast.parse(Path("app/main.py").read_text())
for node in code.body:
    if getattr(node, "name", "") == "request_validation_error":
        exec(
            compile(
                ast.fix_missing_locations(
                    ast.Module(body=[node], type_ignores=[])
                ),
                "<wire>",
                "exec",
            )
        )


@app.put("/exercise")
def exercise(value: ExercisesAll):
    return {}


@app.put("/user")
def user(value: UserCreate):
    return {}


@app.put("/core")
def core(value: UserCore):
    return {}


@app.put("/workout")
def workout(value: WorkoutCreate):
    return {}


@app.put("/history")
def history(value: HistoryBase):
    return {}


client = TestClient(app)
bases = {
    "exercise": {"exercisedatas": "[]"},
    "user": dict(
        username="x",
        nickname="x",
        height=155,
        weight=54,
        height_unit="cm",
        weight_unit="kg",
        isMan=True,
        body_stats={},
        password="synthetic",
        phone_number="synthetic",
        email="synthetic",
    ),
    "core": dict(
        username="x",
        nickname="x",
        height=155,
        weight=54,
        height_unit="cm",
        weight_unit="kg",
    ),
    "workout": dict(id=1, user_email="fixture", routinedatas=[]),
    "history": dict(
        user_email="fixture",
        exercises=[],
        new_record=1,
        workout_time=12,
        like=[],
        dislike=[],
        image=[],
        comment="x",
        nickname="x",
    ),
}
v = {}
for route, base in bases.items():
    for key in list(base) + ["__body__"]:
        for i, value in enumerate(
            [
                None,
                [],
                ["test"],
                [["x", "y"]],
                {},
                0,
                1.75,
                False,
                "invalid",
                "1.0",
            ]
        ):
            body = value if key == "__body__" else {**base, key: value}
            r = client.put("/" + route, json=body)
            v[f"{route}/{key}/{i}"] = [r.status_code, r.json()]
print(json.dumps(v))
