# Build frontend
FROM node:20-alpine AS frontend
WORKDIR /app/webapp

# Copy package files and install dependencies
COPY webapp/package.json webapp/yarn.lock ./
RUN yarn install --frozen-lockfile

# Copy webapp source and build
COPY webapp/ ./
RUN yarn build

# Build backend
FROM rust:1.82-slim AS backend
WORKDIR /app

# Install build dependencies
RUN apt-get update && \
    apt-get install -y libssl-dev pkg-config && \
    rm -rf /var/lib/apt/lists/*

# Copy Cargo files and build dependencies (layer caching)
COPY Cargo.toml Cargo.lock ./
RUN mkdir src && \
    echo "fn main() {}" > src/main.rs && \
    cargo build --release && \
    rm -rf src

# Copy source code and build
COPY src/ ./src/
RUN touch src/main.rs && \
    cargo build --release

# Runtime
FROM debian:bookworm-slim

# Install runtime dependencies and create non-root user
RUN apt-get update && \
    apt-get install -y libssl3 ca-certificates curl && \
    rm -rf /var/lib/apt/lists/* && \
    useradd -m -u 1000 -s /bin/bash deleterr

WORKDIR /app

# Copy binary and frontend from build stages
COPY --from=backend /app/target/release/deleterr .
COPY --from=frontend /app/webapp/dist ./webapp/dist

# Create data directory with correct permissions
RUN mkdir -p /app/data && \
    chown -R deleterr:deleterr /app

# Switch to non-root user
USER deleterr

# Environment defaults
ENV HOST=0.0.0.0 \
    PORT=8585 \
    RUST_LOG=info

EXPOSE 8585

HEALTHCHECK --interval=30s --timeout=10s --start-period=40s --retries=3 \
    CMD curl -f http://localhost:8585/ || exit 1

CMD ["./deleterr"]
