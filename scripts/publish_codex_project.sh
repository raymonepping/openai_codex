#!/usr/bin/env bash
set -euo pipefail

log_info() { echo "[INFO] $*"; }
log_ok()   { echo "[OK] $*"; }
log_warn() { echo "[WARN] $*"; }
log_err()  { echo "[ERROR] $*" >&2; }

REPO_NAME="openai_codex"
ROOT_NAME="openai_codex"

ensure_root() {
  local cwd_basename
  cwd_basename="$(basename "$PWD")"
  if [[ "$cwd_basename" != "$ROOT_NAME" ]]; then
    log_err "Run this script from the project root ($ROOT_NAME). Current: $cwd_basename"
    exit 1
  fi
  if [[ ! -f "server.js" || ! -d "public" ]]; then
    log_err "This doesn't look like the project root (missing server.js/public)."
    exit 1
  fi
}

check_tools() {
  log_info "Checking required tools..."
  command -v git >/dev/null 2>&1 || { log_err "git not found. Install git."; exit 1; }
  log_ok "git found"
  command -v gh  >/dev/null 2>&1 || { log_err "gh (GitHub CLI) not found. Install gh."; exit 1; }
  log_ok "gh found"
}

init_git() {
  if [[ ! -d .git ]]; then
    log_info "Initializing git repository..."
    git init
    git symbolic-ref HEAD refs/heads/main >/dev/null 2>&1 || git checkout -b main
  else
    log_info "Git repository already initialized."
  fi
}

ensure_gitignore() {
  if [[ ! -f .gitignore ]]; then
    log_info "Creating .gitignore..."
    cat > .gitignore <<'EOF'
node_modules
.DS_Store
npm-debug.log*
yarn-debug.log*
yarn-error.log*
EOF
  else
    log_info ".gitignore already present; leaving as is."
  fi
}

repo_exists_remote() {
  gh repo view "$REPO_NAME" >/dev/null 2>&1
}

create_or_verify_repo() {
  if repo_exists_remote; then
    log_info "GitHub repo $REPO_NAME already exists."
  else
    log_info "Creating GitHub repository $REPO_NAME..."
    gh repo create "$REPO_NAME" --source=. --public --disable-issues=false --confirm
  fi
}

configure_remote() {
  local existing_origin expected_url
  if git remote get-url origin >/dev/null 2>&1; then
    existing_origin="$(git remote get-url origin)"
    expected_url="$(gh repo view "$REPO_NAME" --json sshUrl --jq .sshUrl 2>/dev/null || true)"
    if [[ -n "$expected_url" && "$existing_origin" != "$expected_url" ]]; then
      log_warn "origin already set to $existing_origin (expected $expected_url). Not changing."
      log_warn "Update the remote manually if needed, then rerun."
      exit 1
    fi
    log_info "Remote origin already configured."
  else
    expected_url="$(gh repo view "$REPO_NAME" --json sshUrl --jq .sshUrl)"
    log_info "Adding origin remote -> $expected_url"
    git remote add origin "$expected_url"
  fi
}

commit_and_push() {
  git add .
  if [[ -z "$(git status --porcelain)" ]]; then
    log_info "Nothing to commit, working tree clean."
  else
    git commit -m "chore: initial commit for openai_codex" || true
  fi
  log_info "Pushing main to origin..."
  git push -u origin main
}

tag_and_release() {
  local tag="v1.0.0"
  if git rev-parse "$tag" >/dev/null 2>&1; then
    log_info "Tag $tag already exists."
  else
    log_info "Creating tag $tag..."
    git tag -a "$tag" -m "Version 1.0.0"
    git push origin "$tag"
  fi

  if gh release view "$tag" >/dev/null 2>&1; then
    log_info "Release $tag already exists."
  else
    log_info "Creating GitHub release $tag..."
    gh release create "$tag" --title "openai_codex v1.0.0" --notes "Initial release of the OpenAI Codex playground project."
  fi
}

main() {
  ensure_root
  check_tools
  init_git
  ensure_gitignore
  create_or_verify_repo
  configure_remote
  commit_and_push
  tag_and_release
  log_ok "Project published to GitHub with tag v1.0.0."
}

main "$@"
