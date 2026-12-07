# Stage 1: Pasang production dependencies (layer caching)
FROM node:20-alpine AS builder
WORKDIR /app
COPY package*.json ./
RUN npm ci --omit=dev

# Stage 2: Runtime image ringan dengan non-root user
FROM node:20-alpine AS runner
WORKDIR /app
ENV NODE_ENV=production

COPY --from=builder /app/node_modules ./node_modules
COPY src ./src
COPY package.json ./

# Tukar pemilik fail & jalankan sebagai non-root user
RUN chown -R node:node /app
USER node

EXPOSE 3000
CMD ["node", "src/server.js"]