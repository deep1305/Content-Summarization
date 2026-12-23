FROM python:3.12-slim-bookworm

# Same uv version as on your machine
COPY --from=ghcr.io/astral-sh/uv:0.7.8 /uv /bin/uv

ENV UV_COMPILE_BYTECODE=1 \
    UV_LINK_MODE=copy \
    UV_PYTHON_DOWNLOADS=0 \
    PYTHONUNBUFFERED=1

WORKDIR /app

# Dependencies first, so this layer is cached until they change
COPY pyproject.toml uv.lock ./
RUN uv sync --locked --no-dev --no-install-project --no-cache

# Trained model (must exist in the folder you build from)
COPY artifacts/model_trainer artifacts/model_trainer

# Application code
COPY app.py main.py params.yaml ./
COPY config config
COPY src src

ENV PATH="/app/.venv/bin:$PATH"

EXPOSE 8080

CMD ["uvicorn", "app:app", "--host", "0.0.0.0", "--port", "8080"]
