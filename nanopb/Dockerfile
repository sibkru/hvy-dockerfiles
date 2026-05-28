FROM python:3.12-slim

ARG NANOPB_SHA=fc7d53c3fea3ce04af5b98234feaa1c7400f73d6

RUN set -eux; \
  apt-get update; \
  apt-get install -y --no-install-recommends git protobuf-compiler ca-certificates; \
  git init /nanopb; \
  cd /nanopb; \
  git remote add origin https://github.com/nanopb/nanopb.git; \
  git fetch --depth 1 origin "$NANOPB_SHA"; \
  git checkout FETCH_HEAD; \
  rm -rf /nanopb/.git; \
  pip install --no-cache-dir protobuf grpcio-tools; \
  rm -rf /var/lib/apt/lists/*

WORKDIR /workspace
