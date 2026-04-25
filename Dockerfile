# ── Stage 1: builder ──────────────────────────────────────────────────────────
FROM python:3.13-slim AS builder

WORKDIR /build

RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    gcc \
    libffi-dev \
    libssl-dev \
    python3-dev \
    ca-certificates \
    git \
    pkg-config \
    cargo \
    rustc \
    zlib1g-dev \
    libjpeg-dev \
    && rm -rf /var/lib/apt/lists/*

COPY app/requirements.txt .

RUN pip install --upgrade pip \
 && pip install --no-cache-dir --prefix=/install -r requirements.txt

# ── Stage 2: runtime ─────────────────────────────────────────────────────────
FROM python:3.13-slim

WORKDIR /app

RUN apt-get update && apt-get install -y --no-install-recommends \
    libffi8 \
    libssl3 \
    ca-certificates \
    libjpeg62-turbo \
    zlib1g \
    && rm -rf /var/lib/apt/lists/*

# Copy compiled packages from builder
COPY --from=builder /install /usr/local

COPY . .

# Railway: embed keys, certs, and config
COPY railway/keys/ /app/railway/keys/
COPY railway/certs/ /app/railway/certs/
COPY railway/config_issuer_backend.yaml /app/railway/config_issuer_backend.yaml
COPY railway/entrypoint.sh /app/railway/entrypoint.sh
RUN chmod +x /app/railway/entrypoint.sh

RUN mkdir -p /tmp/logs

ENV FLASK_APP="app:create_app"
ENV ISSUER_CONFIG_PATH="/app/railway/config_issuer_backend.yaml"

EXPOSE 5000

CMD ["/app/railway/entrypoint.sh"]
