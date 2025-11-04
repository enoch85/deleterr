# Quick Start Guide

## For Users (Docker)

### 1. Quick Deploy
```bash
# Create environment file
curl -o .env https://raw.githubusercontent.com/enoch85/deleterr/main/.env.example

# Edit with your settings
nano .env

# Create docker-compose.yml
curl -o docker-compose.yml https://raw.githubusercontent.com/enoch85/deleterr/main/docker/prod/docker-compose.yml

# Start
docker-compose up -d

# Check logs
docker-compose logs -f
```

### 2. Access Application
Open browser to: `http://localhost:8585`

## For Developers

### Local Development (Without Docker)

```bash
# Clone repository
git clone https://github.com/enoch85/deleterr.git
cd deleterr

# Install Rust dependencies (if needed)
sudo apt install libssl-dev pkg-config

# Build backend
cargo build
cargo run

# In another terminal, build frontend
cd webapp
yarn install
yarn dev
```

### Development with Docker

```bash
# Build local image
docker build -t deleterr:dev .

# Run
docker run -p 8585:8585 deleterr:dev
```

## Environment Variables (Minimum Required)

```bash
RADARR_URL=http://your-radarr:7878
RADARR_API_KEY=your_api_key_here
SONARR_URL=http://your-sonarr:8989
SONARR_API_KEY=your_api_key_here
OVERSEERR_URL=http://your-overseerr:5055
OVERSEERR_API_KEY=your_api_key_here
```

## Troubleshooting

**Can't connect to services?**
- Use container names or IP addresses, not `localhost`
- In Docker networks, services communicate by service name

**Build failures?**
```bash
# Clean and rebuild
docker-compose down -v
docker-compose build --no-cache
docker-compose up -d
```

**Permission issues?**
```bash
# Set correct PUID/PGID in .env
PUID=1000  # Your user ID (run: id -u)
PGID=1000  # Your group ID (run: id -g)
```

## What's Next?

1. Configure your services in the web UI
2. Review the [DEPLOYMENT.md](DEPLOYMENT.md) for production setup
3. Check [README.md](README.md) for detailed documentation
4. Report issues on [GitHub](https://github.com/enoch85/deleterr/issues)
