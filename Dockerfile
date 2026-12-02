FROM node:20-bookworm-slim

WORKDIR /app

RUN apt-get update \
    && apt-get install -y --no-install-recommends unzip git ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Railway's GitHub build context supplies this file from the repository root.
COPY app-source.zip /tmp/app-source.zip

# Validate and extract the ZIP uploaded to GitHub, then locate package.json.
RUN set -eux; \
    unzip -tq /tmp/app-source.zip; \
    mkdir -p /tmp/app-source; \
    unzip -q /tmp/app-source.zip -d /tmp/app-source; \
    PACKAGE_PATH="$(find /tmp/app-source -type f -name package.json -print -quit)"; \
    test -n "$PACKAGE_PATH"; \
    APP_DIR="${PACKAGE_PATH%/package.json}"; \
    cp -a "$APP_DIR"/. /app/; \
    test -f /app/package.json; \
    rm -rf /tmp/app-source /tmp/app-source.zip

RUN npm install --omit=dev --no-audit --no-fund

ENV NODE_ENV=production
ENV PORT=3000

EXPOSE 3000

CMD ["npm", "start"]
