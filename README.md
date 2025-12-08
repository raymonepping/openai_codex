# OpenAI Codex Greeting App

Minimal Node.js static server that serves a time-aware, themed greeting page with focus cards and live clock.

## Local (Node)
- Install deps: `npm install`
- Run: `npm start` (serves on http://localhost:3000)
- Dev (auto-reload): `npm run dev` (nodemon watches `server.js` and `public/`)
- Docker helpers: `npm run docker:build` and `npm run docker:run`

## App features
- Time-of-day greetings (morning/afternoon/evening) with matching themes and gradients
- Live clock + date, focus meter, hint text, and responsive focus cards grid
- Theme selector (Auto/Morning/Afternoon/Evening) plus keyboard shortcuts: `0`=Auto, `1`=Morning, `2`=Afternoon, `3`=Evening
- Health check: `GET /health` returns `{"status":"ok","uptime":<seconds>}`

## Docker
- Build: `docker build -t openai-codex .`
- Run: `docker run --rm -p 3000:3000 openai-codex`

## Docker Compose
- Up (foreground): `docker-compose up --build`
- Up (detached): `docker-compose up -d --build`
- Down: `docker-compose down`
- Dev note: `docker-compose.yml` bind-mounts `./public` into the container, so HTML/CSS changes reflect on reload without rebuild.
