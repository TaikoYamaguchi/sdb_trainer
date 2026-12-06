FROM python:3.15.2@sha256:05b4c03bc012030c217aa4bcdb7bcb67f24e99701bb3ec73b365d0dd0e1f4d2d
WORKDIR /app

RUN apt-get update && apt-get install -y --no-install-recommends postgresql-client && rm -rf /var/lib/apt/lists/*
COPY requirements.txt ./
RUN python -m pip --isolated install --no-cache-dir --index-url https://pypi.org/simple -r requirements.txt && python -m pip check
COPY . .
