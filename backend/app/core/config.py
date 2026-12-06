import os

PROJECT_NAME = "sdb_trainer"

from test_safety import test_mode, require_test_target

SQLALCHEMY_DATABASE_URI = require_test_target() if test_mode() else os.getenv("DATABASE_URL")

API_V1_STR = "/api/v1"
