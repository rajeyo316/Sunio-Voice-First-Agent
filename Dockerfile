# syntax=docker/dockerfile:1

FROM node:22-bookworm-slim AS builder
WORKDIR /app

# Use Bun binary to install deterministically from bun.lock
COPY --from=oven/bun:1-slim /usr/local/bin/bun /usr/local/bin/bun

COPY package.json bun.lock ./
RUN bun install --frozen-lockfile

COPY . .
RUN npm run lint && npm run build

FROM node:22-bookworm-slim AS runner
WORKDIR /app

ENV NODE_ENV=production \
    PORT=3000 \
    SUNIO_DB_PATH=/app/data/sunio.db \
    SUNIO_KNOWLEDGE_DB_PATH=/app/data/sunio_intent_knowledge_v2.db

COPY --from=oven/bun:1-slim /usr/local/bin/bun /tmp/bun
COPY package.json bun.lock ./
RUN /tmp/bun install --frozen-lockfile --production && rm -f /tmp/bun

COPY --from=builder /app/dist ./dist
COPY --from=builder /app/dist-server ./dist-server
COPY --from=builder /app/server ./server
COPY --from=builder /app/server.ts ./server.ts
COPY --from=builder /app/src ./src
COPY --from=builder /app/public ./public

RUN mkdir -p /app/data/uploads && chown -R node:node /app

USER node

VOLUME ["/app/data"]

EXPOSE 3000

HEALTHCHECK --interval=30s --timeout=5s --start-period=20s --retries=3 \
  CMD node -e "fetch('http://127.0.0.1:' + (process.env.PORT || 3000) + '/api/health').then((r) => { if (!r.ok) process.exit(1); }).catch(() => process.exit(1))"

CMD ["node", "server.ts"]
