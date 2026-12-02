FROM node:20-bookworm-slim

WORKDIR /tmp/source

# The application has a dependency hosted in a Git repository.
# Install Git before npm install so npm can fetch that dependency.
COPY app-source.zip /tmp/app-source.zip
RUN apt-get update \
    && apt-get install -y --no-install-recommends git ca-certificates unzip \
    && unzip -q /tmp/app-source.zip -d /app \
    && rm -rf /var/lib/apt/lists/* /tmp/app-source.zip

WORKDIR /app

RUN npm install --omit=dev

ENV NODE_ENV=production
EXPOSE 3000

CMD ["npm", "start"]
