# One image for Render (ADR-0016): the Flutter web app and the NestJS API on one origin.

# 1. Web app. Flutter pinned to the version the app is built with (frontend/CLAUDE.md).
FROM debian:bookworm-slim AS web
RUN apt-get update && apt-get install -y --no-install-recommends git curl unzip xz-utils ca-certificates \
  && rm -rf /var/lib/apt/lists/*
RUN git clone --depth 1 --branch 3.47.7 https://github.com/flutter/flutter.git /flutter
ENV PATH=/flutter/bin:$PATH
# Render's builder cannot chown; root tar would try to keep the archives' owners and fail.
ENV TAR_OPTIONS=--no-same-owner
RUN flutter config --no-analytics --no-cli-animations && flutter precache --web
WORKDIR /app
COPY frontend/pubspec.yaml frontend/pubspec.lock ./
RUN flutter pub get
COPY frontend/ ./
# Same origin as the API, so the base URL is just the /api path.
RUN flutter build web --release --no-web-resources-cdn --dart-define=API_BASE_URL=/api

# 2. API.
FROM node:24-alpine AS api
WORKDIR /app
COPY backend/package*.json ./
RUN npm ci
COPY backend/tsconfig*.json ./
COPY backend/src ./src
RUN npm run build && npm prune --omit=dev

# 3. Runtime: migrations, then the API that also serves the web app.
FROM node:24-alpine
WORKDIR /app
ENV NODE_ENV=production WEB_DIR=/app/web
COPY --from=api /app/package.json ./
COPY --from=api /app/node_modules ./node_modules
COPY --from=api /app/dist ./dist
COPY backend/drizzle ./drizzle
COPY --from=web /app/build/web ./web
USER node
CMD ["sh", "-c", "node dist/migrate.js && node dist/main.js"]
