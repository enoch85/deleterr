# Docker Configuration

This directory contains Docker configurations for different environments.

## Directory Structure

```
docker/
├── dev/               # Development configuration
│   ├── docker-compose.yml
│   └── nginx.conf
└── prod/              # Production configuration
    ├── docker-compose.yml
    └── nginx.conf
```

## Development (`dev/`)

The development configuration uses LinuxServer.io's nginx container to proxy requests:
- Frontend requests → Dev server on port 5173 (Vite)
- Backend requests (`/api/*`, `/auth/*`) → Backend on port 8081

**Usage:**
```bash
cd docker/dev
docker-compose up -d
```

This is intended for local development when you're running the frontend and backend separately outside of Docker.

## Production (`prod/`)

The production configuration uses the official deleterr image from GHCR:
- Single container with built frontend and backend
- Runs on port 8585
- Includes health checks and security settings
- Data persists to `../../data` (repository root)

**Usage:**
```bash
cd docker/prod
docker-compose up -d
```

**To build locally instead:**
Edit `docker-compose.yml` and uncomment the build section, then:
```bash
cd docker/prod
docker-compose up -d --build
```

For detailed deployment instructions, see [docs/DEPLOYMENT.md](../docs/DEPLOYMENT.md).

## Quick Start

For production deployment from the repository root:
```bash
cd docker/prod
docker-compose up -d
```

Alternatively, download just the production compose file:
```bash
curl -o docker-compose.yml https://raw.githubusercontent.com/enoch85/deleterr/main/docker/prod/docker-compose.yml
docker-compose up -d
```
