FROM node:18-alpine AS base
WORKDIR /usr/src/app

# Install dependencies (only prod for final image)
COPY package.json package-lock.json ./
RUN npm ci --omit=dev

# Copy app
COPY server.js ./server.js
COPY public ./public

# Runtime settings
ENV PORT=3000 NODE_ENV=production
EXPOSE 3000

CMD ["node", "server.js"]
