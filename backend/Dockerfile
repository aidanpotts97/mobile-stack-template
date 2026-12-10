# Optional Snapback server for Fly.io.
# Build context is the folder backend/deploy.sh stages
# (Dockerfile, fly.toml, start.sh, package.json, snapback/schema.q).
FROM node:22-bookworm-slim
WORKDIR /app
COPY package.json ./
RUN npm install --omit=dev --no-audit --no-fund && npm cache clean --force
COPY snapback/schema.q snapback/schema.q
COPY start.sh /app/start.sh
RUN chmod +x /app/start.sh
ENV SNAPBACK_DEPLOYMENT=/data/deployment PORT=8080
EXPOSE 8080
CMD ["/app/start.sh"]
