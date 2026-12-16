# syntax=docker/dockerfile:1

# --- Build the Vite client -------------------------------------------------
FROM node:24-alpine AS client-build
WORKDIR /app

COPY client/package.json client/package-lock.json ./client/
RUN npm --prefix client ci

COPY client ./client

# Optional build-time client configuration (Vite inlines VITE_* values).
# Empty values are unset so the client's built-in defaults still apply.
ARG VITE_API_ORIGIN=
ARG VITE_API_PATH=
ARG VITE_SOCKET_PATH=
ARG VITE_STUN_URLS=
ARG VITE_TURN_CREDENTIALS_URL=
ARG VITE_TURN_URLS=
ARG VITE_TURN_USERNAME=
ARG VITE_TURN_CREDENTIAL=

RUN set -eu; \
    if [ -z "${VITE_API_ORIGIN:-}" ]; then unset VITE_API_ORIGIN; fi; \
    if [ -z "${VITE_API_PATH:-}" ]; then unset VITE_API_PATH; fi; \
    if [ -z "${VITE_SOCKET_PATH:-}" ]; then unset VITE_SOCKET_PATH; fi; \
    if [ -z "${VITE_STUN_URLS:-}" ]; then unset VITE_STUN_URLS; fi; \
    if [ -z "${VITE_TURN_CREDENTIALS_URL:-}" ]; then unset VITE_TURN_CREDENTIALS_URL; fi; \
    if [ -z "${VITE_TURN_URLS:-}" ]; then unset VITE_TURN_URLS; fi; \
    if [ -z "${VITE_TURN_USERNAME:-}" ]; then unset VITE_TURN_USERNAME; fi; \
    if [ -z "${VITE_TURN_CREDENTIAL:-}" ]; then unset VITE_TURN_CREDENTIAL; fi; \
    npm --prefix client run build

# --- Production runtime ----------------------------------------------------
FROM node:24-alpine AS runtime
WORKDIR /app

ENV NODE_ENV=production \
    PORT=4000

COPY package.json package-lock.json ./
RUN npm ci --omit=dev && npm cache clean --force

COPY app.js store.js ./
COPY --from=client-build /app/client/dist ./client/dist

USER node
EXPOSE 4000

HEALTHCHECK --interval=30s --timeout=3s --start-period=10s --retries=3 \
  CMD node -e "fetch('http://127.0.0.1:' + (process.env.PORT || 4000) + '/api/health').then(r => { if (!r.ok) process.exit(1); }).catch(() => process.exit(1));"

CMD ["node", "app.js"]
