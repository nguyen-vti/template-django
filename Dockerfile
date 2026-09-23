# Multi-stage build with uv for 2026 standard
# Stage 1: Build dependencies with uv
FROM python:3.12-slim AS builder

WORKDIR /build

# Install uv
RUN pip install --no-cache-dir uv

# Copy project metadata first for optimal layer caching
COPY pyproject.toml .

# Install dependencies into a virtual environment
RUN uv sync --frozen --no-dev --no-editable --target /opt/venv

# Stage 2: Runtime image
FROM python:3.12-slim AS runtime

WORKDIR /app

# Install runtime system dependencies
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
    ffmpeg \
    libsm6 \
    libxext6 \
    libgl1 \
    zbar-tools \
    libzbar0 \
    libpq5 \
    && rm -rf /var/lib/apt/lists/*

# Copy the virtual environment from builder
COPY --from=builder /opt/venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"

# Set environment variables
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PYTHONPATH="/app"

# Copy application code
COPY . /app

# Ensure .venv exists for uv in dev mode
RUN mkdir -p /app/.venv && uv sync --frozen --no-dev

# Create non-root user for security
RUN useradd -m -u 1000 appuser && \
    chown -R appuser:appuser /app
USER appuser

EXPOSE 8000

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=10s \
    CMD python -c "import django; django.setup()" || exit 1

# For development, use runserver
# For production, use: CMD ["gunicorn", "--bind", "0.0.0.0:8000", "--workers", "4", "--timeout", "120", "apps.wsgi:application"]
CMD ["python", "manage.py", "runserver", "0.0.0.0:8000"]
