FROM node:20-bookworm-slim
# Install git because one of the npm dependencies is fetched from a Git repository.
RUN apt-get update && apt-get install -y --no-install-recommends git ca-certificates && rm -rf /var/lib/apt/lists/*
ENV NODE_ENV=production
WORKDIR /app
COPY package*.json ./
RUN npm install --omit=dev
COPY . .
RUN mkdir -p /data/session /data/session_backups && chown -R node:node /app /data
USER node
ENV SESSION_DIR=/data/session
ENV BACKUP_DIR=/data/session_backups
EXPOSE 3000
CMD ["npm", "start"]
