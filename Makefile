# Makefile - 2026 standard using uv
# All commands use uv for package management and environment handling

.PHONY: help dev install sync migrate run shell test clean venv docker

# Default target
help:
	@echo "Available commands:"
	@echo "  make install    - Install dependencies with uv"
	@echo "  make sync       - Sync dependencies"
	@echo "  make dev        - Start development server via Docker"
	@echo "  make run        - Run dev server locally with uv"
	@echo "  make shell      - Open Django shell"
	@echo "  make migrate    - Run migrations"
	@echo "  make makemigrations - Create migrations"
	@echo "  make superuser   - Create superuser"
	@echo "  make test       - Run tests with pytest"
	@echo "  make clean      - Clean caches and build artifacts"
	@echo "  make venv       - Create uv virtual environment"
	@echo "  make docker     - Build Docker image"

# Install all dependencies (including dev)
install:
	uv sync --all-extras

# Sync dependencies without dev
sync:
	uv sync --frozen

# Install only production dependencies
install-prod:
	uv sync --frozen --no-dev

# Run dev server locally (requires uv)
run:
	uv run python manage.py runserver 0.0.0.0:8000

# Start development with Docker Compose
dev:
	docker compose --profile dev up -d app db redis
	docker compose logs -f app

# Start dev and attach to app container logs
dev-attach:
	docker compose --profile dev up -d app db redis
	docker compose attach app

# Open Django shell
shell:
	uv run python manage.py shell

# Run migrations
migrate:
	uv run python manage.py migrate

# Create migrations
makemigrations:
	uv run python manage.py makemigrations

# Create superuser
superuser:
	uv run python manage.py createsuperuser --email admin@localhost.com --username admin

# Collect static files
collectstatic:
	uv run python manage.py collectstatic --noinput

# Run tests
test:
	uv run pytest

# Run tests with coverage
test-cov:
	uv run pytest --cov=apps --cov-report=html

# Run linting
lint:
	uv run ruff check .
	uv run ruff format .
	uv run pycodestyle .

# Format code
format:
	uv run ruff format .
	uv run autopep8 --in-place --aggressive --aggressive -r apps/

# Create uv virtual environment
venv:
	uv venv
	uv sync

# Build Docker image
docker:
	docker build -t django-template:$(shell git describe --tags --always 2>/dev/null || echo latest) .

# Push Docker image
docker-push:
	docker push django-template:latest

# Run migrations in Docker
docker-migrate:
	docker compose run --rm app python manage.py migrate

# Create superuser in Docker
docker-superuser:
	docker compose run --rm app python manage.py createsuperuser

# Clean caches and artifacts
clean:
	find . -type d -name __pycache__ -exec rm -rf {} + 2>/dev/null || true
	find . -type f -name "*.pyc" -delete 2>/dev/null || true
	rm -rf .pytest_cache .coverage htmlcov .ruff_cache
	rm -rf dist/ build/ *.egg-info/
	uv cache clean

# Show environment info
env:
	uv python info
	uv pip list
