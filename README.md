# OpenAI Codex Greeting App

Minimal Node.js static server serving a time-aware, themed greeting page with live clock, focus tools, and developer-friendly shortcuts.

## Local (Node)
- Install deps: `npm install`
- Run: `npm start` (serves on http://localhost:3000)
- Dev (auto-reload): `npm run dev` (nodemon watches `server.js` and `public/`)
- Docker helpers: `npm run docker:build` and `npm run docker:run`

## App highlights
- Time-of-day greetings (morning/afternoon/evening) with matching themes/gradients
- Live clock + date; focus meter and day timeline with current-time marker
- Focus windows grid and “Today’s focus” goals (3 goals, saved to localStorage)
- Theme selector (Auto/Morning/Afternoon/Evening) plus keyboard shortcuts: `0`=Auto, `1`=Morning, `2`=Afternoon, `3`=Evening, `H`=Help overlay, `G`=Grid overlay
- Settings drawer (gear icon): clock format (12/24h), shortcut enable/disable, default theme mode
- Help overlay + layout grid overlay; health check: `GET /health` returns `{"status":"ok","uptime":<seconds>}`

## Docker
- Build: `docker build -t openai-codex .`
- Run: `docker run --rm -p 3000:3000 openai-codex`

## Docker Compose
- Up (foreground): `docker-compose up --build`
- Up (detached): `docker-compose up -d --build`
- Down: `docker-compose down`
- Dev note: `docker-compose.yml` bind-mounts `./public` into the container, so HTML/CSS changes reflect on reload without rebuild.

## Publishing to GitHub
- Script: `scripts/publish_codex_project.sh`
- From project root: `chmod +x scripts/publish_codex_project.sh && ./scripts/publish_codex_project.sh --version 1.0.2`
- The script checks tools, initializes git if needed, creates/links the `openai_codex` GitHub repo, bumps `package.json` version, pushes `main`, tags `v<version>`, creates a matching release, and prints verification commands.
