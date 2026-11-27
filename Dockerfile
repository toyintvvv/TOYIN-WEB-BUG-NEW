FROM node:20-bookworm-slim

WORKDIR /app

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates unzip git \
    && rm -rf /var/lib/apt/lists/*

COPY app-source.zip /tmp/app-source.zip
RUN unzip -q /tmp/app-source.zip -d /app \
    && rm /tmp/app-source.zip \
    && npm install --omit=dev

ENV NODE_ENV=production
EXPOSE 3000

CMD ["npm", "start"]
