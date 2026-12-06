FROM python:3.15.2@sha256:05b4c03bc012030c217aa4bcdb7bcb67f24e99701bb3ec73b365d0dd0e1f4d2d
RUN python -VV && python -m pip --version
RUN python -m pip --isolated install --index-url https://pypi.org/simple --retries 2 --timeout 20 alembic==1.20.1 Authlib==1.9.11 fastapi==0.165.2 pydantic==2.14.4 celery==5.7.0 redis==8.2.0 ipython==9.19.1 itsdangerous==2.2.0 Jinja2==3.1.6 pytest==9.2.0 requests==2.34.2 SQLAlchemy==2.1.10 uvicorn==0.55.0 passlib==1.9.6 bcrypt==5.1.0 sqlalchemy-utils==0.43.0 python-multipart==0.0.34 PyJWT==2.15.1 pytz==2026.6 aiofiles==25.1.0 Pillow==13.0.0 psycopg2==2.9.13 twilio==9.14.0 sqlakeyset==2.0.1796008381 firebase_admin==7.8.0
RUN python -m pip check && python -m pip list --format=json
