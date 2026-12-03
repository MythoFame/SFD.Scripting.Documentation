# SFD documentation sync.
# Sources are proprietary HTML bundled with the game; they are copied verbatim,
# never generated.

sfd_dir := env("SFD_DIR", env("HOME") / ".local/share/Steam/steamapps/common/Superfighters Deluxe")
api_src := sfd_dir + "/Content/Data/Misc/ScriptAPI/html"
tut_src := sfd_dir + "/Content/Data/Misc/ScriptTutorials"

default:
    @just --list

# Copy Doxygen Script API (api-src/) into ./api/. Mirrors exactly; stale files are removed.
sync-api:
    #!/usr/bin/env bash
    set -euo pipefail
    src="{{ api_src }}"
    test -d "$src" || { echo "error: missing $src (set SFD_DIR=... to your game folder)"; exit 1; }
    test -n "$(ls -A "$src")" || { echo "error: source empty, aborting to avoid wiping ./api/"; exit 1; }
    mkdir -p ./api
    rsync -a --delete "$src/" ./api/
    echo "synced $(find ./api -type f | wc -l) files into ./api/"

# Copy raw script tutorials (tut-src/) into ./tutorials/. Mirrors exactly; stale files are removed.
sync-tutorials:
    #!/usr/bin/env bash
    set -euo pipefail
    src="{{ tut_src }}"
    test -d "$src" || { echo "error: missing $src (set SFD_DIR=... to your game folder)"; exit 1; }
    test -n "$(ls -A "$src")" || { echo "error: source empty, aborting to avoid wiping ./tutorials/"; exit 1; }
    mkdir -p ./tutorials
    rsync -a --delete "$src/" ./tutorials/
    echo "synced $(find ./tutorials -type f | wc -l) files into ./tutorials/"

# Sync both docs. Run on dev, preview, then merge to master to publish.
sync: sync-api sync-tutorials

# Go to dev, sync both docs, and commit api/ + tutorials/ if anything changed.
# Usage: just sync-commit v=1.2.3  (v is optional, used in the commit message)
sync-commit v="":
    #!/usr/bin/env bash
    set -euo pipefail
    git checkout -q dev
    just sync
    git add api tutorials
    if git diff --cached --quiet -- api tutorials; then
      echo "no doc changes, nothing to commit"
      exit 0
    fi
    if [ -n "{{ v }}" ]; then
      msg="docs: sync with game version {{ v }}"
    else
      msg="docs: sync bundled script docs"
    fi
    git commit -m "$msg" -- api tutorials
    echo "committed on dev; publish with: git checkout master && git merge dev && git push"

# Serve this folder locally for preview (landing + both docs).
serve port="8000":
    python3 -m http.server {{ port }}

# Remove synced output (recoverable via re-sync). Does not touch game files.
clean:
    rm -rf ./api ./tutorials
    @echo "cleaned ./api ./tutorials (run 'just sync' to restore)"
