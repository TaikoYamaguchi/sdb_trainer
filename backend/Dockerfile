FROM python:3.15.3@sha256:d7b6a37ac99f6b70421289ab39653d5afa3442dbf8da38fe9da1faed005561d8 AS builder
WORKDIR /build
COPY build.lock ./
RUN python -m pip --isolated install --no-cache-dir --disable-pip-version-check \
    --require-hashes --only-binary=:all: -r build.lock
COPY requirements.txt runtime.lock ./
# Only psycopg2 needs compilation. Never copy the compiler or build environment.
RUN python -m pip --isolated install --no-cache-dir --disable-pip-version-check \
    --require-hashes --no-build-isolation --ignore-installed --prefix=/install \
    -r runtime.lock -r requirements.txt

FROM python:3.15.3-slim-trixie@sha256:b70a7fb3e60ceaf202ec9643be7d05cfddd334840ec58c54cda64242d743e41d
WORKDIR /app
# Keep the PostgreSQL CLI and libpq runtime closure at the reviewed versions.
RUN apt-get update -o APT::Update::Error-Mode=any \
    && apt-get install -y --no-install-recommends --no-remove \
        libcom-err2=1.47.2-3+b12 \
        libgdbm-compat4t64=1.24-2 \
        libgssapi-krb5-2=1.21.3-5+deb13u2 \
        libk5crypto3=1.21.3-5+deb13u2 \
        libkeyutils1=1.6.3-6 \
        libkrb5-3=1.21.3-5+deb13u2 \
        libkrb5support0=1.21.3-5+deb13u2 \
        libldap2=2.6.10+dfsg-1 \
        libperl5.40=5.40.1-6+deb13u1 \
        libpq5=17.12-0+deb13u1 \
        libsasl2-2=2.1.28+dfsg1-9 \
        libsasl2-modules-db=2.1.28+dfsg1-9 \
        perl-modules-5.40=5.40.1-6+deb13u1 \
        perl=5.40.1-6+deb13u1 \
        postgresql-client-17=17.12-0+deb13u1 \
        postgresql-client-common=278+deb13u1 \
        postgresql-client=17+278+deb13u1 \
        sensible-utils=0.0.25 \
    && rm -rf /var/lib/apt/lists/*
COPY --from=builder /install/ /usr/local/
RUN python -m pip check
COPY . .
