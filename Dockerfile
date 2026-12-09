FROM node:18-alpine AS frontend-builder
WORKDIR /app/frontend

COPY src/frontend/package*.json ./
RUN npm ci --only=production

COPY src/frontend/ ./
RUN npm run build

FROM python:3.11-slim AS backend-deps
WORKDIR /app/backend

RUN apt-get update && apt-get install -y --no-install-recommends \
    libpq-dev gcc \
    && rm -rf /var/lib/apt/lists/*

COPY src/backend/requirements.txt ./requirements.txt
RUN pip install --no-cache-dir --upgrade pip && \
    pip install --no-cache-dir -r requirements.txt

FROM python:3.11-slim AS app

WORKDIR /app

RUN apt-get update && apt-get install -y --no-install-recommends \
    nginx supervisor curl \
    && rm -rf /var/lib/apt/lists/*

COPY --from=backend-deps /usr/local/lib/python3.11/site-packages /usr/local/lib/python3.11/site-packages
COPY --from=backend-deps /usr/local/bin /usr/local/bin

COPY --from=frontend-builder /app/frontend/build /usr/share/nginx/html

COPY src/backend/src/ ./backend/src/

COPY deploy/nginx.conf /etc/nginx/conf.d/default.conf
COPY deploy/supervisord.conf /etc/supervisor/conf.d/supervisord.conf

EXPOSE 80

CMD ["/usr/bin/supervisord", "-c", "/etc/supervisor/conf.d/supervisord.conf"]

FROM node:18-slim AS tests

WORKDIR /app

RUN apt-get update && apt-get install -y --no-install-recommends \
    python3 python3-pip python3-venv \
    libpq-dev gcc \
    && rm -rf /var/lib/apt/lists/*

COPY src/backend/requirements.txt ./backend-requirements.txt
RUN pip3 install --no-cache-dir --break-system-packages -r backend-requirements.txt

COPY src/frontend/package*.json ./frontend/
RUN cd frontend && npm ci

COPY src/backend/src/ ./src/
COPY src/backend/tests/ ./tests/
COPY src/backend/pytest.ini ./pytest.ini

COPY src/frontend/ ./frontend/

COPY scripts/run-tests.sh /app/scripts/run-tests.sh
RUN chmod +x /app/scripts/run-tests.sh

CMD ["/app/scripts/run-tests.sh"]