# OpenAI Codex Greeting App

Minimal Node.js static server serving a time-aware, themed greeting page with live clock, focus tools, and developer-friendly shortcuts.

## Quick start (Node)
- Install deps: `npm install`
- Dev (auto-reload): `npm run dev` then open http://localhost:3000
- Prod: `npm start`
- Docker helpers: `npm run docker:build` and `npm run docker:run`

## App highlights
- Time-of-day greetings (morning/afternoon/evening) with matching themes/gradients
- Live clock + date; focus meter and day timeline with current-time marker
- Focus windows grid and “Today’s focus” goals (3 goals, saved via API with localStorage fallback; `data/goals.json` on server)
- Theme selector (Auto/Morning/Afternoon/Evening) plus keyboard shortcuts: `0`=Auto, `1`=Morning, `2`=Afternoon, `3`=Evening, `H`=Help overlay, `G`=Grid overlay, `T`=Toggle goals
- Settings drawer (gear icon): clock format (12/24h), shortcut enable/disable, default theme mode
- Help overlay + layout grid overlay; health check: `GET /health` returns `{"status":"ok","uptime":<seconds>}`

## Docker
- Dev container: `npm run dev:docker` (service `app-dev`, mounts source, runs nodemon)
- Prod container: `npm run prod:docker` (service `app`, built image)
- Manual build: `docker build -t openai-codex .`
- Manual run: `docker run --rm -p 3000:3000 openai-codex`

## Docker Compose
- Up dev: `docker-compose up app-dev`
- Up prod: `docker-compose up --build app`
- Down: `docker-compose down`

## Goals API
- Data stored in `data/goals.json` (gitignored).
- `GET /api/goals?date=YYYY-MM-DD` → `{ date, goals: { goal1, goal2, goal3 } }` (defaults to today if date missing).
- `POST /api/goals` with `{ date?, goal1, goal2, goal3 }` saves goals (date defaults to today).
- Frontend loads from API on startup; falls back to localStorage if API unavailable. Saves to both localStorage and API on goal save.

## CI
- Minimal GitHub Actions workflow (`.github/workflows/node-ci.yml`) installs deps and runs `npm run lint` (or a fallback check).

## Publishing to GitHub
- Script: `scripts/publish_codex_project.sh`
- From project root: `chmod +x scripts/publish_codex_project.sh && ./scripts/publish_codex_project.sh --version 1.0.2`
- The script checks tools, initializes git if needed, creates/links the `openai_codex` GitHub repo, bumps `package.json` version, pushes `main`, tags `v<version>`, creates a matching release, and prints verification commands (notes that `data/goals.json` is local-only).
