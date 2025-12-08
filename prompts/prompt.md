# Personal Day Console v2 — Codex Master Prompt

Context:
- Node project in `MacOS_Environment/openai_codex` serving static files from `public/` via `server.js`.
- Frontend: time-aware greeting UI (themes, focus meter, day timeline, goals, shortcuts, overlays, settings drawer).
- Backend: basic Node HTTP server with `/health` and a JSON goals API backed by `data/goals.json` (gitignored).
- Tooling: Dockerfile, docker-compose (`app` for prod, `app-dev` for nodemon dev), publish script (`scripts/publish_codex_project.sh` with `--version`), README, MIT license, CI workflow.

Goal:
Regenerate/maintain the “Personal Day Console v2” demo showing Codex across frontend, backend, Docker, CI, and release automation. Keep it small and understandable.

Tasks to ensure:
1) Backend (server.js)
   - Keep static serving and `/health`.
   - Goals API with file-backed storage at `data/goals.json`:
     * GET `/api/goals?date=YYYY-MM-DD` -> `{ date, goals: {goal1, goal2, goal3}}` (defaults to today; empty strings if none).
     * POST `/api/goals` with `{date?, goal1, goal2, goal3}` saves/merges and returns stored object.
     * Create `data/` and file on first write; use Node core only; handle errors with 500 JSON.

2) Frontend (public/index.html)
   - Keep existing greeting/themes/timeline/meter/settings/shortcuts.
   - Goals section:
     * On load, fetch `/api/goals` for today; fallback to localStorage.
     * On save, write to localStorage AND POST to `/api/goals`; show checkmark; log failures.
     * Keyboard shortcut `T` toggles goals section.

3) Docker / scripts
   - Dockerfile: minimal prod image (npm ci --omit=dev; node server.js).
   - docker-compose:
     * `app` prod service (NODE_ENV=production).
     * `app-dev` service mounts source, keeps container node_modules, runs `npm run dev` (nodemon).
   - package.json scripts:
     * `dev`, `start`, `docker:build`, `docker:run`, `dev:docker`, `prod:docker`, `lint` (simple node --check).

4) CI
   - `.github/workflows/node-ci.yml`: on push/PR, Node 20, npm install, run lint/test/build fallback (or `npm run dev -- --help`).

5) Publish script (`scripts/publish_codex_project.sh`)
   - Flags: `--version X.Y.Z`, `-h/--help`.
   - Checks git/gh/node; ensures git init/main, .gitignore; bumps package.json version; creates/links GitHub repo `openai_codex`; commits (`chore: release vX.Y.Z`), pushes main; tags/pushes `vX.Y.Z`; creates GH release; prints verification commands and DONE line noting `data/goals.json` is local-only.

6) README
   - Quick start (npm install, npm run dev, open 3000).
   - Docker usage (dev/prod), services noted.
   - Goals API summary and `data/goals.json` is gitignored.
   - CI note.
   - Release instructions via publish script.

Files to touch if regenerating:
- server.js, public/index.html, package.json, Dockerfile, docker-compose.yml, README.md, .gitignore, scripts/publish_codex_project.sh, .github/workflows/node-ci.yml, prompts/prompt.md.

Non-negotiables:
- Use vanilla JS (no new deps).
- Do not remove existing features; only extend.
- Keep data/goals.json ignored by git.
- Keep logging style in publish script (`[INFO]/[OK]/[WARN]/[ERROR]/[DONE]`).
