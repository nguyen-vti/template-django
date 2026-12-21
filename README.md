# Django Template Project (2026 Standard)

Modern Django 5.2 LTS template using **uv** for package management, **Docker** for development, and industry-standard tooling.

## Tech Stack

| Component | Version | Description |
|-----------|---------|-------------|
| Python | 3.12+ (LTS) | Core runtime |
| Django | 5.2.x | Web framework |
| DRF | 3.16.x | REST framework |
| Package Manager | uv | Fast, Rust-based Python package manager |
| Container | Docker + Compose | Dev/prod containerization |
| Linter/Formatter | ruff + autopep8 | Code quality |
| Testing | pytest + pytest-django | Test framework |
| API Docs | drf-yasg (Swagger/ReDoc) | Auto-generated API docs |
| Auth | djoser + DRF SimpleJWT | JWT authentication |

## Quick Start

### Option 1: Docker (Recommended)

```bash
# Clone the repository
git clone <repo-url>
cd template-django

# Copy environment file
cp .env.example .env

# Start development environment
make dev

# Access the application
open http://localhost:8000
# API Docs: http://localhost:8000/api/
# Redoc: http://localhost:8000/doc/
```

### Option 2: Local with uv (Native)

```bash
# Clone the repository
git clone <repo-url>
cd template-django

# Install uv if not already installed
curl -LsSf https://astral.sh/uv/install.sh | sh

# Install dependencies
make install

# Run migrations
make migrate

# Create superuser (optional)
make superuser

# Start development server
make run
```

## Daily Development Commands

```bash
# Run server
make run

# Create migrations
make makemigrations

# Apply migrations
make migrate

# Run tests
make test

# Lint and format
make lint
make format

# Django shell
make shell

# Docker-based development
make dev          # Start Docker containers
make docker       # Build Docker image
make docker-migrate  # Run migrations in Docker
```

## Docker Commands

```bash
# Start all services (app + db + redis)
docker compose --profile dev up -d

# Stop all services
docker compose --profile dev down

# Run a command inside the app container
docker compose run --rm app python manage.py shell
docker compose run --rm app python manage.py migrate
docker compose run --rm app python manage.py createsuperuser

# View logs
docker compose logs -f app

# Build and run tests
docker compose run --rm app make test
```

## Project Structure

```
.
├── apps/                  # Django applications
│   ├── core/             # Core app (User model, auth, views)
│   │   ├── models.py
│   │   ├── serializers.py
│   │   ├── views.py
│   │   └── utils.py
│   └── example/          # Example app
├── apps/
│   ├── settings.py       # Django settings
│   ├── urls.py           # URL configuration
│   ├── asgi.py           # ASGI config
│   └── wsgi.py           # WSGI config
├── .github/workflows/    # CI/CD pipelines
├── .vscode/              # VSCode settings & extensions
├── fixtures/             # Test fixtures
├── pyproject.toml        # Project metadata & dependencies (uv)
├── Dockerfile            # Multi-stage Docker build
├── docker-compose.yml    # Development compose config
├── Makefile              # Command shortcuts
├── manage.py             # Django management utility
└── .env.example          # Environment variable template
```

## Environment Variables

Copy `.env.example` to `.env` and configure:

```bash
cp .env.example .env
```

Key variables:
- `DEBUG` - Set to `false` in production
- `SECRET_KEY` - Use a secure random key
- `DB_*` - Database configuration
- `EMAIL_*` - SMTP configuration
- `CORS_ORIGIN_WHITELIST` - Allowed CORS origins

## Dependency Management

This project uses **uv** instead of pip.

```bash
# Install all dependencies (prod + dev)
uv sync --all-extras

# Install production only
uv sync --frozen --no-dev

# Add a new dependency
uv add <package-name>

# Add dev dependency
uv add --group dev <package-name>

# Remove a dependency
uv remove <package-name>

# Update lock file
uv lock --upgrade

# Export to requirements.txt (if needed)
uv pip compile pyproject.toml -o requirements.txt

# Check outdated packages
uv pip list --outdated
```

## Testing

```bash
# Run all tests
make test

# Run tests with coverage
make test-cov

# Run specific test file
uv run pytest apps/core/tests.py

# Run with verbose output
uv run pytest -v
```

## CI/CD

The project includes GitHub Actions workflow (`.github/workflows/release.yml`):
1. **Verify** - Install dependencies, lint, and run tests
2. **Build** - Build and push Docker image to GHCR
3. **Deploy** - Deploy to staging/production on version tags

## Contributing

1. Create a feature branch
2. Make your changes
3. Run `make lint` and `make test`
4. Commit and push
5. Open a Pull Request

## Migration Notes

### From pip/requirements.txt to uv/pyproject.toml

| Old Command | New Command |
|-------------|-------------|
| `pip install -r requirements.txt` | `uv sync` |
| `pip install package` | `uv add package` |
| `pip freeze > requirements.txt` | `uv lock` |
| `python -m venv venv` | `uv venv` |
| `source venv/bin/activate` | Not needed (uv manages env) |
| `pip list` | `uv pip list` |
| `make venv` | `make venv` (now uses uv) |

### Docker Compose Profiles

- **dev/local** (default): Includes app + postgres + redis
- **production**: Add `--profile production` flag

## License

MIT License - see `LICENSE.md` for details.
