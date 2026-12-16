FROM python:3.15.3@sha256:d7b6a37ac99f6b70421289ab39653d5afa3442dbf8da38fe9da1faed005561d8
WORKDIR /app

# Keep the glibc runtime, tools and headers at the same Debian security revision.
RUN apt-get update -o APT::Update::Error-Mode=any \
    && apt-get install -y --no-install-recommends --no-remove \
        libc-bin=2.41-12+deb13u6 \
        libc-dev-bin=2.41-12+deb13u6 \
        libc6=2.41-12+deb13u6 \
        libc6-dev=2.41-12+deb13u6 \
        libunbound8=1.26.3-0+deb13u1 \
        linux-libc-dev=6.12.121-1 \
        postgresql-client=17+278+deb13u1 \
        postgresql-client-17=17.12-0+deb13u1 \
        postgresql-client-common=278+deb13u1 \
    && rm -rf /var/lib/apt/lists/*
COPY requirements.txt ./
RUN python -m pip --isolated install --no-cache-dir --index-url https://pypi.org/simple -r requirements.txt && python -m pip check
COPY . .
