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
# Pin the PG client, worker tools and native Tk and Pillow dependencies.
RUN apt-get update -o APT::Update::Error-Mode=any \
    && apt-get install -y --no-install-recommends --no-remove \
        fontconfig-config=2.15.0-2.3 \
        fonts-dejavu-core=2.37-8 \
        fonts-dejavu-mono=2.37-8 \
        libatomic1=14.2.0-19 \
        libbrotli1=1.1.0-2+deb13u1 \
        libcom-err2=1.47.2-3+b12 \
        libexpat1=2.9.0-1~deb13u1 \
        libfontconfig1=2.15.0-2.3 \
        libfreetype6=2.13.3+dfsg-1+deb13u2 \
        libfribidi0=1.0.16-1 \
        libgdbm-compat4t64=1.24-2 \
        libglib2.0-0t64=2.84.4-3~deb13u5 \
        libgraphite2-3=1.3.14-2+deb13u1 \
        libgssapi-krb5-2=1.21.3-5+deb13u2 \
        libharfbuzz0b=10.2.0-1+deb13u1 \
        libk5crypto3=1.21.3-5+deb13u2 \
        libkeyutils1=1.6.3-6 \
        libkrb5-3=1.21.3-5+deb13u2 \
        libkrb5support0=1.21.3-5+deb13u2 \
        libldap2=2.6.10+dfsg-1 \
        libperl5.40=5.40.1-6+deb13u1 \
        libpng16-16t64=1.6.48-1+deb13u6 \
        libpq5=17.12-0+deb13u1 \
        libproc2-0=2:4.0.4-9 \
        libsasl2-2=2.1.28+dfsg1-9 \
        libsasl2-modules-db=2.1.28+dfsg1-9 \
        libtcl8.6=8.6.16+dfsg-1 \
        libtk8.6=8.6.16-1 \
        libx11-6=2:1.8.12-1 \
        libx11-data=2:1.8.12-1 \
        libxau6=1:1.0.11-1 \
        libxcb1=1.17.0-2+b1 \
        libxdmcp6=1:1.1.5-1 \
        libxext6=2:1.3.4-1+b3 \
        libxft2=2.3.6-1+b4 \
        libxrender1=1:0.9.12-1 \
        libxss1=1:1.2.3-1+b3 \
        perl-modules-5.40=5.40.1-6+deb13u1 \
        perl=5.40.1-6+deb13u1 \
        postgresql-client-17=17.12-0+deb13u1 \
        postgresql-client-common=278+deb13u1 \
        postgresql-client=17+278+deb13u1 \
        procps=2:4.0.4-9 \
        sensible-utils=0.0.25 \
        x11-common=1:7.7+24+deb13u1 \
    && rm -rf /var/lib/apt/lists/*
COPY --from=builder /install/ /usr/local/
RUN python -m pip check
COPY . .
