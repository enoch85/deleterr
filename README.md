# deleterr

## Overview

deleterr is an application that integrates Radarr, Overseerr, Sonarr, and Tautulli (ROST) to automatically delete media once it has been watched by the requesting user.

- **Backend:** Rust
- **Frontend:** VueJS, TypeScript, Tailwind

## Quick Start with Docker

### Using Docker Compose (Recommended)

1. Create a `.env` file from the example:
   ```bash
   cp .env.example .env
   ```

2. Edit `.env` with your configuration:
   ```bash
   nano .env
   ```

3. Start the container:
   ```bash
   cd docker/prod
   docker-compose up -d
   ```

4. Access deleterr at `http://localhost:8585`

### Using Docker directly

Pull from GitHub Container Registry:
```bash
docker pull ghcr.io/enoch85/deleterr:latest

docker run -d \
  --name deleterr \
  -p 8585:8585 \
  -v ./data:/app/data \
  -e RADARR_URL=http://radarr:7878 \
  -e RADARR_API_KEY=your_key \
  -e SONARR_URL=http://sonarr:8989 \
  -e SONARR_API_KEY=your_key \
  -e OVERSEERR_URL=http://overseerr:5055 \
  -e OVERSEERR_API_KEY=your_key \
  ghcr.io/enoch85/deleterr:latest
```

### Building locally

```bash
# From repository root
docker build -t deleterr:local .

# Run using docker-compose
cd docker/prod
# Edit docker-compose.yml to uncomment the build section
docker-compose up -d
```

## Configuration

### Environment Variables

| Variable | Required | Default | Description |
|----------|----------|---------|-------------|
| `HOST` | No | `0.0.0.0` | Host to bind to |
| `PORT` | No | `8585` | Port to listen on |
| `RUST_LOG` | No | `info` | Log level (debug, info, warn, error) |
| `COOKIE_SECURE` | No | `false` | Set to `true` when using HTTPS |
| `RADARR_URL` | Yes | - | Radarr server URL |
| `RADARR_API_KEY` | Yes | - | Radarr API key |
| `SONARR_URL` | Yes | - | Sonarr server URL |
| `SONARR_API_KEY` | Yes | - | Sonarr API key |
| `OVERSEERR_URL` | Yes | - | Overseerr server URL |
| `OVERSEERR_API_KEY` | Yes | - | Overseerr API key |
| `TAUTULLI_URL` | No | - | Tautulli server URL |
| `TAUTULLI_API_KEY` | No | - | Tautulli API key |

### Data Persistence

The application stores data in `/app/data` inside the container. Make sure to mount a volume:

```yaml
volumes:
  - ./data:/app/data
```

## Development

### Prerequisites

When you build using cargo it may complain about missing some packages. Install them:

```bash
sudo apt install libssl-dev pkg-config
```

### Local Development Setup

1. Clone the repository:
   ```bash
   git clone https://github.com/enoch85/deleterr.git
   cd deleterr
   ```

2. Build the backend:
   ```bash
   cargo build
   cargo run
   ```

3. Build the frontend:
   ```bash
   cd webapp
   yarn install
   yarn build
   ```

## Features

**To reach MVP**

- [x] View requests with available media
- [x] Display if the requesting user has watched the media
- [x] Mark or unmark a media as excluded from automatic deletion
- [x] Delete movies
- [ ] Delete shows or seasons
- [ ] Allow marking specific users that are exempted from automatic deletion
- [ ] Allow marking specific media files that are exempted from automatic deletion
- [x] Setup credentials and authentication requirement
- [x] Use persistent store for ROST instead of .env file
- [ ] **Setup schedule for automatic deletion**
- [x] Mobile friendly

**Additional features planned**

- [ ] Allow for time based deletion
- [ ] Handle TV shows in Sonarr
- [ ] Notification to the users when their file has been removed
- [ ] Notification to the user when their file is about to be deleted due to time based limits
- [ ] Allow user to request more time before file is removed - customizable

## Requirements

This application requires access to the Radarr, Sonarr, Overseerr, and Tautulli APIs.

## Documentation

- **[Quick Start Guide](docs/QUICKSTART.md)** - Get started quickly with Docker or development setup
- **[Deployment Guide](docs/DEPLOYMENT.md)** - Complete production deployment instructions
- **[Production Changes](docs/PRODUCTION_CHANGES.md)** - Detailed changelog of production-ready improvements

## Contributing

Contributions are welcome! As the project is in its early stages and likely niche, feel free to open issues, propose new features, or submit pull requests. For major changes, please open an issue first to discuss the changes.

### Code Formatting

This project uses:
- **rustfmt** for Rust code formatting
- **Prettier** for frontend code (TypeScript, Vue)

Run formatting before committing:
```bash
# Format Rust code
cargo fmt --all

# Format frontend code
cd webapp
yarn lintfix
```

## License

This project is licensed under the MIT License.
