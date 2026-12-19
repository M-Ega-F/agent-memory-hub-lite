# Small production image. Node 22 includes native fetch and AbortSignal.timeout.
FROM node:22-alpine

ENV NODE_ENV=production \
    PORT=8080 \
    NODE_OPTIONS=--max-old-space-size=192

WORKDIR /app

COPY package.json ./
RUN npm install --omit=dev --no-audit --no-fund \
    && npm cache clean --force

COPY --chown=node:node server.mjs ./server.mjs

USER node
EXPOSE 8080

CMD ["node", "server.mjs"]
