# SFD documentation sync.
# Sources are proprietary HTML bundled with the game; they are copied verbatim,
# never generated. `just sync` runs the whole workflow: copy, post-process,
# commit if anything changed.

sfd_dir := env("SFD_DIR", env("HOME") / ".local/share/Steam/steamapps/common/Superfighters Deluxe")
api_src := sfd_dir + "/Content/Data/Misc/ScriptAPI/html"
tut_src := sfd_dir + "/Content/Data/Misc/ScriptTutorials"

default:
    @just --list

# Full workflow: go to dev, copy both docs, post-process, commit if anything changed.
# Usage: just sync v=1.2.3  (v is optional, used in the commit message)
sync v="":
    #!/usr/bin/env bash
    set -euo pipefail
    git checkout -q dev
    just _copy-api
    just _copy-tutorials
    just post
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

# Post-process synced output. Add new normalization steps here; sync always runs this.
post:
    #!/usr/bin/env bash
    set -euo pipefail
    cp ./assets/tutorials.css ./tutorials/style.css
    echo "patched tutorials stylesheet from assets/tutorials.css"
    python3 - <<'EOF'
    import re, glob
    for p in glob.glob('tutorials/*.html'):
        html = open(p).read()
        # Tag every C# snippet explicitly (all pre.nfo blocks are C#).
        html = re.sub(r'(<pre class="nfo">)<code>', r'\1<code class="language-csharp">', html)
        def wrap(m):
            inner = m.group(1)
            if '<code' in inner:
                return m.group(0)
            return '<pre class="nfo"><code class="language-csharp">' + inner + '</code></pre>'
        html = re.sub(r'<pre class="nfo">(.*?)</pre>', wrap, html, flags=re.S)
        # Load vendored highlight.js once per page (idempotent).
        if '../assets/highlight.min.js' not in html:
            assert html.count('</body>') == 1, p
            html = html.replace('</body>',
                '<script src="../assets/highlight.min.js"></script>\n<script>hljs.highlightAll();</script>\n</body>')
            open(p, 'w').write(html)
    print("tagged C# blocks and injected highlight.js")
    EOF
    find ./api ./tutorials -type d -exec chmod 755 {} +
    find ./api ./tutorials -type f -exec chmod 644 {} +
    echo "normalized permissions (dirs 755, files 644)"
    if command -v oxipng >/dev/null; then
      find ./api ./tutorials -name '*.png' -print0 | xargs -0 -r oxipng -o 4 --strip safe --quiet
      echo "optimized PNGs ($(find ./api ./tutorials -name '*.png' | wc -l) files)"
    else
      echo "warning: oxipng not installed, skipping PNG optimization"
    fi

# Copy Doxygen Script API (api-src/) into ./api/. Mirrors exactly; stale files are removed.
_copy-api:
    #!/usr/bin/env bash
    set -euo pipefail
    src="{{ api_src }}"
    test -d "$src" || { echo "error: missing $src (set SFD_DIR=... to your game folder)"; exit 1; }
    test -n "$(ls -A "$src")" || { echo "error: source empty, aborting to avoid wiping ./api/"; exit 1; }
    mkdir -p ./api
    rsync -a --delete "$src/" ./api/
    echo "synced $(find ./api -type f | wc -l) files into ./api/"

# Copy raw script tutorials (tut-src/) into ./tutorials/. Mirrors exactly; stale files are removed.
_copy-tutorials:
    #!/usr/bin/env bash
    set -euo pipefail
    src="{{ tut_src }}"
    test -d "$src" || { echo "error: missing $src (set SFD_DIR=... to your game folder)"; exit 1; }
    test -n "$(ls -A "$src")" || { echo "error: source empty, aborting to avoid wiping ./tutorials/"; exit 1; }
    mkdir -p ./tutorials
    rsync -a --delete "$src/" ./tutorials/
    echo "synced $(find ./tutorials -type f | wc -l) files into ./tutorials/"

# Serve this folder locally for preview (landing + both docs).
serve port="8000":
    python3 -m http.server {{ port }}

# Remove synced output (recoverable via re-sync). Does not touch game files.
clean:
    rm -rf ./api ./tutorials
    @echo "cleaned ./api ./tutorials (run 'just sync' to restore)"
