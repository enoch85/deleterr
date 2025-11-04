# Build frontend
FROM node:20-alpine AS frontend
WORKDIR /app
COPY git-clone/webapp/package.json git-clone/webapp/yarn.lock ./
RUN yarn install --frozen-lockfile
COPY git-clone/webapp/ ./
RUN yarn build && ls -la /app/dist || echo "ERROR: dist folder not created"

# Build backend
FROM rust:1.82-slim AS backend
WORKDIR /app
RUN apt-get update && apt-get install -y libssl-dev pkg-config && rm -rf /var/lib/apt/lists/*
COPY git-clone/Cargo.toml git-clone/Cargo.lock ./
COPY git-clone/src/ ./src/
COPY --from=frontend /app/dist ./webapp/dist
RUN cargo build --release

# Runtime
FROM debian:bookworm-slim
RUN apt-get update && apt-get install -y libssl3 ca-certificates && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY --from=backend /app/target/release/deleterr .
COPY --from=frontend /app/dist ./webapp/dist
RUN ls -la /app/webapp/dist/ && echo "✓ Frontend files copied successfully" || echo "ERROR: Frontend files missing"
EXPOSE 8585
CMD ["./deleterr"]
