from app.db import models
from fastapi import FastAPI, Depends
from fastapi.exceptions import RequestValidationError
from fastapi.responses import JSONResponse
from starlette.requests import Request
from app.db.session import engine
import uvicorn

from app.api.api_v1.routers.users import users_router
from app.api.api_v1.routers.auth import auth_router
from app.api.api_v1.routers.workout import workout_router
from app.api.api_v1.routers.history import history_router
from app.api.api_v1.routers.exercise import exercise_router
from app.api.api_v1.routers.comment import comment_router
from app.api.api_v1.routers.videos import videos_router
from app.api.api_v1.routers.images import images_router
from app.api.api_v1.routers.version import version_router
from app.api.api_v1.routers.famous import famous_router
from app.api.api_v1.routers.interview import interview_router
from app.api.api_v1.routers.notification import notification_router
from app.core.request_drain import http_admission
from app.core import config
from app.db.session import SessionLocal
from test_safety import assert_test_engine
from app.core.auth import get_current_active_user
from app.core.celery_app import celery_app
from app import tasks
from fastapi.middleware.cors import CORSMiddleware

models.Base.metadata.create_all(bind=engine)

app = FastAPI(
    title=config.PROJECT_NAME,
    docs_url="/api/cksdnr1/docs",
    openapi_url="/api",
    separate_input_output_schemas=False,
)


# Form encoding has no JSON null value. Retain the published v1 client schema
# for FastAPI's generated OAuth forms and its legacy validation error envelope.
generate_openapi = app.openapi


def openapi():
    schema = generate_openapi()
    components = schema["components"]["schemas"]
    for path in ("/api/signup", "/api/token"):
        content = schema["paths"][path]["post"]["requestBody"]["content"]
        form = content["application/x-www-form-urlencoded"]["schema"][
            "$ref"
        ].split("/")[-1]
        for prop in components[form]["properties"].values():
            variants = prop.get("anyOf", [])
            if len(variants) == 2 and {"type": "null"} in variants:
                prop.update(
                    next(
                        variant
                        for variant in variants
                        if variant != {"type": "null"}
                    )
                )
                del prop["anyOf"]
    errors = components["ValidationError"]["properties"]
    errors.pop("input", None)
    errors.pop("ctx", None)
    return schema


app.openapi = openapi


@app.exception_handler(RequestValidationError)
async def request_validation_error(request, exc):
    errors = []
    messages = {
        "missing": ("field required", "value_error.missing"),
        "int": ("value is not a valid integer", "type_error.integer"),
        "float": ("value is not a valid float", "type_error.float"),
        "bool": ("value could not be parsed to a boolean", "type_error.bool"),
        "string": ("str type expected", "type_error.str"),
        "list": ("value is not a valid list", "type_error.list"),
        "dict": ("value is not a valid dict", "type_error.dict"),
        "model_attributes_type": (
            "value is not a valid dict",
            "type_error.dict",
        ),
    }
    for error in exc.errors():
        kind = error["type"]
        category = kind.split("_")[0]
        if kind == "json_invalid":
            errors.append(
                {
                    "type": kind,
                    "loc": error["loc"],
                    "msg": error["msg"],
                    "input": {},
                    "ctx": {"error": error["ctx"]["error"]},
                }
            )
            continue
        if kind != "missing" and "input" in error and error["input"] is None:
            msg, code = (
                "none is not an allowed value",
                "type_error.none.not_allowed",
            )
        elif (
            kind == "value_error"
            and str(error.get("ctx", {}).get("error")) == messages["int"][0]
        ):
            msg, code = messages["int"]
        elif kind == "string_pattern_mismatch":
            pattern = error["ctx"]["pattern"]
            errors.append(
                dict(
                    loc=error["loc"],
                    msg=f'string does not match regex "{pattern}"',
                    type="value_error.str.regex",
                    ctx={"pattern": pattern},
                )
            )
            continue
        else:
            msg, code = messages.get(
                kind, messages.get(category, (error["msg"], kind))
            )
        errors.append(dict(loc=error["loc"], msg=msg, type=code))
    return JSONResponse(status_code=422, content={"detail": errors})


app.state.session_factory = SessionLocal


@app.middleware("http")
async def db_session_middleware(request: Request, call_next):
    async with http_admission() as admitted:
        if not admitted:
            return JSONResponse({"detail": "Database temporarily unavailable"}, status_code=503)
        return await dispatch_db_request(request, call_next)


async def dispatch_db_request(request, call_next):
    db = request.app.state.session_factory()
    request.state.db = db
    try:
        assert_test_engine(db.get_bind())
        response = await call_next(request)
        if response.status_code < 400:
            db.commit()
        else:
            db.rollback()
        return response
    except BaseException:
        db.rollback()
        raise
    finally:
        db.close()


app.add_middleware(
    CORSMiddleware,
    allow_origins=["http://localhost:3000"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.get("/api/v1")
async def root():
    return {"message": "hello from Backend"}


@app.get("/api/v1/task")
async def example_task():
    celery_app.send_task("app.tasks.example_task", args=["Hello World"])

    return {"message": "success"}


# Routers
app.include_router(
    users_router,
    prefix="/api/v1",
    tags=["users"],
    dependencies=[Depends(get_current_active_user)],
)
app.include_router(auth_router, prefix="/api", tags=["auth"])
app.include_router(workout_router, prefix="/api", tags=["workout"])
app.include_router(history_router, prefix="/api", tags=["history"])
app.include_router(exercise_router, prefix="/api", tags=["exercise"])
app.include_router(comment_router, prefix="/api", tags=["comment"])
app.include_router(videos_router, prefix="/api", tags=["videos"])
app.include_router(images_router, prefix="/api", tags=["images"])
app.include_router(version_router, prefix="/api", tags=["version"])
app.include_router(famous_router, prefix="/api", tags=["famous"])
app.include_router(interview_router, prefix="/api", tags=["interview"])
app.include_router(notification_router, prefix="/api", tags=["notification"])

if __name__ == "__main__":
    uvicorn.run("main:app", host="0.0.0.0", reload=True, port=8888, access_log=False)
