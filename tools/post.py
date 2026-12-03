#!/usr/bin/env python3
"""Post-process synced docs. Run via `just post`; `just sync` always runs this.

Steps (add new normalization here, keep each one idempotent):
  1. Copy assets/tutorials.css over tutorials/style.css (game markup untouched).
  2. Normalize permissions (dirs 755, files 644).
  3. Losslessly optimize PNGs with oxipng (skipped if not installed).
  4. Tag every C# snippet and inject the vendored highlight.js loader.
"""

import re
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
API = ROOT / "api"
TUTORIALS = ROOT / "tutorials"


def patch_stylesheet() -> None:
    src = ROOT / "assets" / "tutorials.css"
    dst = TUTORIALS / "style.css"
    shutil.copyfile(src, dst)
    print(f"patched {dst.relative_to(ROOT)} from {src.relative_to(ROOT)}")


def normalize_permissions() -> None:
    for d in (API, TUTORIALS):
        for p in d.rglob("*"):
            if p.is_symlink():
                continue
            p.chmod(0o755 if p.is_dir() else 0o644)
    print("normalized permissions (dirs 755, files 644)")


def optimize_pngs() -> None:
    if shutil.which("oxipng") is None:
        print("warning: oxipng not installed, skipping PNG optimization")
        return
    pngs = [p for d in (API, TUTORIALS) for p in d.rglob("*.png")]
    subprocess.run(
        ["oxipng", "-o", "4", "--strip", "safe", "--quiet", *pngs], check=True
    )
    print(f"optimized PNGs ({len(pngs)} files)")


def highlight_tutorials() -> None:
    for p in sorted(TUTORIALS.glob("*.html")):
        html = p.read_text()
        # Tag every C# snippet explicitly (all pre.nfo blocks are C#).
        html = re.sub(r'(<pre class="nfo">)<code>', r'\1<code class="language-csharp">', html)
        html = re.sub(
            r'<pre class="nfo">(.*?)</pre>',
            lambda m: m.group(0)
            if "<code" in m.group(1)
            else f'<pre class="nfo"><code class="language-csharp">{m.group(1)}</code></pre>',
            html,
            flags=re.S,
        )
        # Load vendored highlight.js once per page (idempotent).
        if "../assets/highlight.min.js" not in html:
            assert html.count("</body>") == 1, p
            html = html.replace(
                "</body>",
                '<script src="../assets/highlight.min.js"></script>\n'
                "<script>hljs.highlightAll();</script>\n</body>",
            )
            p.write_text(html)
    print("tagged C# blocks and injected highlight.js")


def main() -> None:
    for d in (API, TUTORIALS):
        if not d.is_dir():
            sys.exit(f"error: missing {d} (run the copy step first)")
    patch_stylesheet()
    normalize_permissions()
    optimize_pngs()
    highlight_tutorials()


if __name__ == "__main__":
    main()
