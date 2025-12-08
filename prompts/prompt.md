# Personal Day Console v2 - Codex Master Prompt

**Context**

You are working in a Node project located at:

`MacOS_Environment/openai_codex`

Current setup:

- Backend:
  - `server.js` is a minimal Node HTTP server (no frameworks).
  - Serves static files from `public/`.
  - Provides a `/health` endpoint.
  - Provides a JSON goals API backed by `data/goals.json` (folder and file are created on first write, and `data/` is ignored by git).

- Frontend:
  - `public/index.html` is a single self contained HTML file with inline CSS and JS.
  - It implements a time aware greeting UI:
    - Themes per time of day (morning, afternoon, evening)
    - Live clock and date
    - Focus meter
    - Day timeline with a moving marker
    - Today’s goals section
    - Keyboard shortcuts and overlays
    - Settings drawer stored in localStorage

- Tooling and automation:
  - `Dockerfile` for a minimal Node production image.
  - `docker-compose.yml` with:
    - `app` for production
    - `app-dev` for nodemon based development

  - `scripts/publish_codex_project.sh`:
    - Supports `--version X.Y.Z` and `--help`
    - Bumps `package.json` version
    - Ensures git repo and `main` branch
    - Uses `gh` to create or reuse GitHub repo `openai_codex`
    - Commits, pushes, tags `vX.Y.Z`, and creates a GitHub release

  - `README.md` with quick start, Docker usage, goals API description, CI, and release notes
  - MIT `LICENSE`
  - `.github/workflows/node-ci.yml`:
    - Node 20
    - Installs dependencies
    - Runs a basic lint/check step

  - `.gitignore` ignores `node_modules`, logs, `.DS_Store`, and `data/`

**Goal**

Regenerate and maintain the “Personal Day Console v2” demo as a small, understandable project that showcases Codex working across:

- Frontend (index.html)
- Backend (server.js)
- Docker and docker-compose
- CI workflow
- Release automation with tags and GitHub releases

The overall behavior should remain the same, but code can be refactored and improved as long as functionality and endpoints are preserved.

---

### 1) Backend behavior (server.js)

Keep and ensure:

- Static file serving from `public/`
- `/health` endpoint that returns JSON `{ status: "ok", uptime: <seconds> }`

Goals API:

- File backed storage at `data/goals.json`

- Use Node core modules only (no new dependencies)

- API shape:
  - `GET /api/goals?date=YYYY-MM-DD`
    - Returns JSON:

      ```json
      {
        "date": "YYYY-MM-DD",
        "goals": {
          "goal1": "...",
          "goal2": "...",
          "goal3": "..."
        }
      }
      ```

    - `date` query parameter is optional; default is today in local time.
    - If there is no data for that date, return empty strings for `goal1` to `goal3`.

  - `POST /api/goals`
    - Accepts JSON body:

      ```json
      {
        "date": "YYYY-MM-DD" (optional, defaults to today),
        "goal1": "...",
        "goal2": "...",
        "goal3": "..."
      }
      ```

    - Saves or merges data into `data/goals.json`.
    - Returns the stored object in the same shape as the GET response.

- Implementation details:
  - Create `data/` and `data/goals.json` on first write if they do not exist.
  - Use safe file read/write with proper try/catch.
  - On errors, respond with HTTP 500 and a small JSON error payload.
  - Keep existing logging behavior (method, URL, timestamp) for all requests.

---

### 2) Frontend behavior (public/index.html)

Maintain the existing UX:

- Time based greeting and themes (morning, afternoon, evening)
- Animated gradients and glass style main card
- Live clock and date
- Focus meter that varies by time of day
- Day timeline bar with a moving marker based on current time
- Focus windows section (morning, afternoon, evening)
- Today’s goals section
- Keyboard shortcuts and overlays:
  - 0, 1, 2, 3 for theme selection
  - H for help overlay
  - G for layout grid overlay
  - T for toggling the goals section

- Settings drawer:
  - Clock format (24h / 12h)
  - Keyboard shortcuts enabled / disabled
  - Default theme mode (Auto, Morning, Afternoon, Evening)
  - Settings persisted in localStorage

Goals integration:

- On load:
  - Fetch `/api/goals` for today.
  - If the API responds correctly, populate Goal 1 / 2 / 3 from the API.
  - If the API fails or is unavailable, fall back to values from localStorage.

- On save (per row or global, depending on implementation):
  - Write the current goals to localStorage.
  - Send a `POST /api/goals` with `date` and all three goals.
  - Show a small confirmation (for example a checkmark icon that briefly appears).
  - If the POST fails, keep localStorage as the source of truth and optionally log the error to console.

Technical constraints:

- Keep everything self contained in `index.html` with inline `<style>` and `<script>`.
- Use only vanilla JavaScript (no external libraries, no module imports).
- You may refactor into a controller pattern (for example `GreetingController`) to keep the code readable and maintainable.
- Do not remove existing features; extend or reorganize them.

---

### 3) Dockerfile and docker-compose

Dockerfile:

- Simple production image:
  - Use a small official Node image
  - Copy package files and run `npm ci` or `npm install` with dev dependencies omitted for production
  - Copy source files
  - Set `NODE_ENV=production`
  - Default command `node server.js`

docker-compose.yml:

- Keep two services:
  - `app`:
    - Production style container
    - Builds from the Dockerfile
    - Exposes port 3000
    - `NODE_ENV=production`

  - `app-dev`:
    - For local development
    - Mounts the project folder into the container
    - Keeps `node_modules` inside the container if needed
    - Uses `npm run dev` with nodemon

- Ensure that editing `public/index.html` in dev mode is immediately reflected on page reload.

---

### 4) package.json scripts

Ensure these scripts exist and work as described:

- `"start"`: start the server for production (for example `node server.js`).
- `"dev"`: development mode (nodemon, watching JS + HTML + CSS).
- `"docker:build"`: build the Docker image.
- `"docker:run"`: run the production container.
- `"dev:docker"`: `docker-compose up` for the dev service.
- `"prod:docker"`: `docker-compose up --build` for the prod service.
- `"lint"`: simple check script (for example `node --check server.js` and/or a minimal `npm test` placeholder) so CI has something to execute.

---

### 5) CI workflow (.github/workflows/node-ci.yml)

Requirements:

- Trigger on:
  - `push`
  - `pull_request`

- Job:
  - Use Node 20.
  - `npm install` or `npm ci`.
  - Run the `lint` script or a minimal fallback (for example `npm run lint || npm run dev -- --help`).

Keep the workflow minimal, but valid and green for this project.

---

### 6) Publish script (scripts/publish_codex_project.sh)

Behavior:

- Interface:
  - `./scripts/publish_codex_project.sh --version X.Y.Z`
  - `./scripts/publish_codex_project.sh -h` or `--help`

- Responsibilities:
  - Check presence of `git`, `gh`, and `node`.
  - Ensure the script is run from the project root (`openai_codex`) and that `server.js` and `public/` exist.
  - If needed, initialize git, create `main` branch, and generate a basic `.gitignore` (without overwriting existing).
  - Update `package.json` version field to the specified `X.Y.Z` using Node.
  - Ensure there is a GitHub repo named `openai_codex`:
    - If it does not exist, create it and set `origin`.
    - If it exists, reuse it and verify `origin` matches.

  - Stage files, create a commit like `chore: release vX.Y.Z` if there are changes, and push `main`.
  - Create and push tag `vX.Y.Z` if it does not exist yet.
  - Create a GitHub release for `vX.Y.Z` if it does not exist.
  - At the end, print verification commands:
    - `git log --oneline --decorate -5`
    - `git tag --list`
    - `git show vX.Y.Z`
    - `gh release list`
    - `gh release view vX.Y.Z`

- Logging:
  - Use `[INFO]`, `[OK]`, `[WARN]`, `[ERROR]` and a final `[DONE]` line.
  - Final line should mention that `data/goals.json` is local only and not part of the release.

---

### 7) README and .gitignore

README.md should:

- Explain quick start:
  - `npm install`
  - `npm run dev`
  - Open `http://localhost:3000`

- Explain Docker usage for dev and prod:
  - `npm run dev:docker`
  - `npm run prod:docker`

- Explain the goals API:
  - `/api/goals` endpoints
  - Data stored in `data/goals.json`
  - That `data/goals.json` is gitignored and local only.

- Mention the CI workflow and what it runs.
- Document the publish script and how to cut a release:
  - Example: `./scripts/publish_codex_project.sh --version 1.0.4`

.gitignore should:

- Ignore at least:
  - `node_modules`
  - `.DS_Store`
  - `npm-debug.log*`
  - `yarn-debug.log*`
  - `yarn-error.log*`
  - `data/`

---

### Files Codex is allowed to modify

You may create or modify only these files:

- `server.js`
- `public/index.html`
- `package.json`
- `Dockerfile`
- `docker-compose.yml`
- `README.md`
- `.gitignore`
- `scripts/publish_codex_project.sh`
- `.github/workflows/node-ci.yml`
- `prompts/prompt.md` (this prompt file)

Do not modify any other files.

---

### Non-negotiable constraints

- Use vanilla JS only on the frontend and backend (no new dependencies).
- Do not remove existing visible features; only improve or extend them.
- Keep `data/goals.json` in `data/`, and ensure `data/` remains ignored by git.
- Keep the logging style of the publish script as described.
- Output fully working file contents, and keep the project small and easy to read.

---
