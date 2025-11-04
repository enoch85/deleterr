# Production Deployment Guide

## Overview

This guide covers deploying deleterr in a production environment using Docker and GitHub Container Registry (ghcr.io).

## Pre-deployment Checklist

### Security
- [ ] Set `COOKIE_SECURE=true` if using HTTPS
- [ ] Configure proper SSL/TLS certificates for HTTPS
- [ ] Review and restrict network access
- [ ] Use strong, unique API keys for all services
- [ ] Enable firewall rules to limit access to necessary ports only
- [ ] Consider implementing rate limiting at the reverse proxy level

### Configuration
- [ ] Create `.env` file with all required variables
- [ ] Configure Radarr, Sonarr, Overseerr, and Tautulli URLs and API keys
- [ ] Set appropriate timezone (`TZ` variable)
- [ ] Configure data volume for persistence
- [ ] Review resource limits in `docker/prod/docker-compose.yml`

### Monitoring
- [ ] Configure logging to external service (optional)
- [ ] Set up health check monitoring
- [ ] Configure alerts for container failures
- [ ] Set up backup strategy for `/app/data` volume

## Deployment Options

### Option 1: Using Docker Compose (Recommended)

1. **Clone or download the repository:**
   ```bash
   git clone https://github.com/enoch85/deleterr.git
   cd deleterr
   ```

2. **Create and configure `.env` file:**
   ```bash
   cp .env.example .env
   nano .env
   ```

3. **Pull and start the container:**
   ```bash
   cd docker/prod
   docker-compose pull
   docker-compose up -d
   ```

4. **Verify the deployment:**
   ```bash
   docker-compose logs -f deleterr
   curl http://localhost:8585
   ```

### Option 2: Using Docker directly

```bash
docker pull ghcr.io/enoch85/deleterr:latest

docker run -d \
  --name deleterr \
  --restart unless-stopped \
  -p 8585:8585 \
  -v /path/to/data:/app/data \
  -e HOST=0.0.0.0 \
  -e PORT=8585 \
  -e COOKIE_SECURE=false \
  -e RADARR_URL=http://radarr:7878 \
  -e RADARR_API_KEY=your_radarr_api_key \
  -e SONARR_URL=http://sonarr:8989 \
  -e SONARR_API_KEY=your_sonarr_api_key \
  -e OVERSEERR_URL=http://overseerr:5055 \
  -e OVERSEERR_API_KEY=your_overseerr_api_key \
  -e TAUTULLI_URL=http://tautulli:8181 \
  -e TAUTULLI_API_KEY=your_tautulli_api_key \
  ghcr.io/enoch85/deleterr:latest
```

## Reverse Proxy Configuration

### Nginx

Copy the included production nginx config to your nginx configuration directory:

```bash
cp docker/prod/nginx.conf /etc/nginx/sites-available/deleterr
ln -s /etc/nginx/sites-available/deleterr /etc/nginx/sites-enabled/
nginx -t
systemctl reload nginx
```

For SSL/TLS, uncomment the HTTPS section in `docker/prod/nginx.conf` and configure your certificates.

### Traefik

Add labels to your `docker/prod/docker-compose.yml`:

```yaml
services:
  deleterr:
    labels:
      - "traefik.enable=true"
      - "traefik.http.routers.deleterr.rule=Host(`deleterr.yourdomain.com`)"
      - "traefik.http.routers.deleterr.entrypoints=websecure"
      - "traefik.http.routers.deleterr.tls.certresolver=myresolver"
      - "traefik.http.services.deleterr.loadbalancer.server.port=8585"
```

### Caddy

Create a Caddyfile:

```
deleterr.yourdomain.com {
    reverse_proxy deleterr:8585
}
```

## Updates

### Manual Updates

```bash
cd docker/prod
docker-compose pull
docker-compose up -d
```

### Automated Updates with Watchtower

Add to your `docker/prod/docker-compose.yml`:

```yaml
services:
  watchtower:
    image: containrrr/watchtower
    volumes:
      - /var/run/docker.sock:/var/run/docker.sock
    command: --interval 300 deleterr
```

## Backup and Recovery

### Backup

The application stores all data in `/app/data`. To backup:

```bash
cd docker/prod
docker-compose stop deleterr
tar -czf deleterr-backup-$(date +%Y%m%d).tar.gz ../../data
docker-compose start deleterr
```

### Restore

```bash
cd docker/prod
docker-compose stop deleterr
tar -xzf deleterr-backup-YYYYMMDD.tar.gz -C ../..
docker-compose start deleterr
```

## Troubleshooting

### View Logs

```bash
cd docker/prod
docker-compose logs -f deleterr
```

### Check Health Status

```bash
docker inspect --format='{{json .State.Health}}' deleterr | jq
```

### Access Container Shell

```bash
cd docker/prod
docker-compose exec deleterr /bin/bash
```

### Common Issues

**Cannot connect to services:**
- Verify all URLs are accessible from the container
- Check API keys are correct
- Ensure network connectivity between containers

**Permission errors:**
- Verify PUID/PGID match your host user
- Check volume mount permissions

**Build failures:**
- Ensure Docker has sufficient resources
- Check internet connectivity for package downloads

## Performance Tuning

### Resource Limits

Adjust in `docker/prod/docker-compose.yml`:

```yaml
deploy:
  resources:
    limits:
      cpus: '2.0'
      memory: 1G
    reservations:
      cpus: '0.5'
      memory: 256M
```

### Logging

Limit log size:

```yaml
logging:
  driver: "json-file"
  options:
    max-size: "10m"
    max-file: "3"
```

## GitHub Container Registry

### Pulling Images

Images are automatically published to ghcr.io when new releases/tags are created.

Available tags:
- `latest` - Latest release
- `v*.*.*` - Semantic version tags (e.g., v1.0.0)
- `v*.*` - Minor version tags (e.g., v1.0)
- `v*` - Major version tags (e.g., v1)

```bash
docker pull ghcr.io/enoch85/deleterr:latest
docker pull ghcr.io/enoch85/deleterr:v1.0.0
```

### Building and Pushing (for maintainers)

The GitHub Actions workflow automatically builds and pushes images when:
- A new version tag is pushed (v*.*.*)
- A new release is published on GitHub
- Manually triggered via workflow dispatch

**To create a new release:**
```bash
git tag v1.0.0
git push origin v1.0.0
```

Or create a release through the GitHub web interface.

## Environment Variables Reference

See `.env.example` for a complete list of all supported environment variables.

## Support

For issues, feature requests, or contributions:
- GitHub Issues: https://github.com/enoch85/deleterr/issues
- GitHub Discussions: https://github.com/enoch85/deleterr/discussions
