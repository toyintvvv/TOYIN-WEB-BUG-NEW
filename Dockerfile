FROM node:20-bookworm-slim

WORKDIR /tmp/source

# The GitHub repository stores the application source in app-source.zip.
COPY app-source.zip /tmp/app-source.zip

RUN apt-get update \
    && apt-get install -y --no-install-recommends unzip \
    && unzip -q /tmp/app-source.zip -d /app \
    && rm -rf /var/lib/apt/lists/* /tmp/app-source.zip

WORKDIR /app

RUN npm install --omit=dev

ENV NODE_ENV=production
EXPOSE 3000

CMD ["npm", "start"]
