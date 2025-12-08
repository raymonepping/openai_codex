#!/usr/bin/env bash
set -euo pipefail

log_info() { echo "[INFO] $*"; }
log_ok()   { echo "[OK] $*"; }
log_warn() { echo "[WARN] $*"; }
log_err()  { echo "[ERROR] $*" >&2; }

REPO_NAME="openai_codex"
ROOT_NAME="openai_codex"
VERSION="1.0.0"
TAG="v${VERSION}"

usage() {
  cat <<EOF
Usage: ./scripts/publish_codex_project.sh [--version X.Y.Z] [--help|-h]

Options:
  --version X.Y.Z   Set release version (default: ${VERSION})
  -h, --help        Show this help and exit
EOF
}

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
  command -v node >/dev/null 2>&1 || { log_err "node not found. Install Node.js for version bumping."; exit 1; }
  log_ok "node found"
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

parse_args() {
  while [[ $# -gt 0 ]]; do
    case "$1" in
      -h|--help)
        usage
        exit 0
        ;;
      --version)
        shift || { log_err "--version requires a value (e.g., --version 1.0.2)"; exit 1; }
        VERSION="$1"
        TAG="v${VERSION}"
        ;;
      *)
        log_warn "Unknown option: $1 (ignored)"
        ;;
    esac
    shift || true
  done
  log_info "Using version $VERSION (tag $TAG)"
}

update_package_version() {
  if [[ ! -f package.json ]]; then
    log_warn "package.json not found; skipping package version bump."
    return
  fi
  log_info "Setting package.json version to $VERSION..."
  VERSION="$VERSION" node - <<'EOF'
const fs = require('fs');
const path = require('path');
const pkgPath = path.join(process.cwd(), 'package.json');
const version = process.env.VERSION;
const pkg = JSON.parse(fs.readFileSync(pkgPath, 'utf8'));
pkg.version = version;
fs.writeFileSync(pkgPath, JSON.stringify(pkg, null, 2) + '\n');
EOF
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
  local existing_origin repo_pattern remote_url

  if git remote get-url origin >/dev/null 2>&1; then
    existing_origin="$(git remote get-url origin)"
    # Accept both HTTPS and SSH if they clearly point to the same GitHub repo.
    repo_pattern="github.com/.*/${REPO_NAME}.git"

    if [[ "$existing_origin" =~ $repo_pattern ]]; then
      log_info "Remote origin already points to GitHub repo: $existing_origin"
      return
    fi

    log_warn "origin already set to $existing_origin which does not look like a GitHub repo named ${REPO_NAME}."
    log_warn "Update the remote manually if needed, then rerun."
    exit 1
  else
    # No origin yet, add one using GitHub CLI info.
    remote_url="$(gh repo view "$REPO_NAME" --json sshUrl,url --jq '.sshUrl // .url')"
    if [[ -z "$remote_url" ]]; then
      log_err "Could not determine GitHub remote URL for ${REPO_NAME}."
      exit 1
    fi
    log_info "Adding origin remote -> $remote_url"
    git remote add origin "$remote_url"
  fi
}


commit_and_push() {
  git add .
  if [[ -z "$(git status --porcelain)" ]]; then
    log_info "Nothing to commit, working tree clean."
  else
    git commit -m "chore: release ${TAG}" || true
  fi
  log_info "Pushing main to origin..."
  git push -u origin main
}

tag_and_release() {
  local tag="$TAG"
  if git rev-parse "$tag" >/dev/null 2>&1; then
    log_info "Tag $tag already exists locally; ensuring it is pushed..."
    git push origin "$tag" || log_warn "Could not push existing tag $tag"
  else
    log_info "Creating tag $tag..."
    git tag -a "$tag" -m "Version ${VERSION}"
    git push origin "$tag"
  fi

  if gh release view "$tag" >/dev/null 2>&1; then
    log_info "Release $tag already exists."
  else
    log_info "Creating GitHub release $tag..."
    gh release create "$tag" --title "openai_codex v${VERSION}" --notes "Release ${VERSION} of the OpenAI Codex playground project."
  fi
}

print_verification() {
  cat <<EOF
[INFO] Verification commands you can run:
  cd MacOS_Environment/openai_codex
  git log --oneline --decorate -5
  git tag --list
  git show ${TAG}
  gh release list
  gh release view ${TAG}
EOF
}

main() {
  parse_args "$@"
  ensure_root
  check_tools
  init_git
  ensure_gitignore
  update_package_version
  create_or_verify_repo
  configure_remote
  commit_and_push
  tag_and_release
  log_ok "Project published to GitHub with tag ${TAG}."
  print_verification
  log_ok "[DONE] openai_codex ${VERSION} released as tag ${TAG}. Note: data/goals.json is local-only and not part of the release."
}

main "$@"
