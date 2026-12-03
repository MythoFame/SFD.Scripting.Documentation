#!/usr/bin/env python3
"""Post-process synced docs. Run via `just post`; `just sync` always runs this.

Steps (add new normalization here, keep each one idempotent):
  1. Replace tutorials/style.css with a one-line import of assets/tutorials.css.
  2. Append assets/doxygen-dark.css to api/doxygen.css (dark-mode overlay).
  3. Replace api/SFDLogoAPI.png with the committed assets/SFDLogoAPI.png.
  4. Normalize permissions (dirs 755, files 644).
  4. Losslessly optimize PNGs with oxipng (skipped if not installed).
  5. Tag every C# snippet and inject the vendored highlight.js loader.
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
    dst = TUTORIALS / "style.css"
    dst.write_text('@import url("../assets/tutorials.css");\n')
    print(f"patched {dst.relative_to(ROOT)} to import assets/tutorials.css")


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
    subprocess.run(
        ["oxipng", "-o", "4", "--strip", "safe", "--quiet", "-r", str(API), str(TUTORIALS)],
        check=True,
    )
    count = sum(1 for d in (API, TUTORIALS) for _ in d.rglob("*.png"))
    print(f"optimized PNGs ({count} files)")


def replace_logo() -> None:
    src = ROOT / "assets" / "SFDLogoAPI.png"
    dst = API / "SFDLogoAPI.png"
    shutil.copyfile(src, dst)
    print(f"replaced {dst.relative_to(ROOT)} with {src.relative_to(ROOT)}")


THEME_MARKER = "/* SFD dark theme overlay"


def append_doxygen_theme() -> None:
    src = ROOT / "assets" / "doxygen-dark.css"
    dst = API / "doxygen.css"
    css = dst.read_text()
    # Strip any previously appended block (post must survive repeat runs
    # without an intervening rsync); the theme always lives at EOF.
    css = css.split(THEME_MARKER)[0].rstrip() + "\n"
    with open(dst, "w") as f:
        f.write(css + "\n" + src.read_text())
    print(f"appended dark theme to {dst.relative_to(ROOT)}")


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
    append_doxygen_theme()
    replace_logo()
    normalize_permissions()
    optimize_pngs()
    highlight_tutorials()


if __name__ == "__main__":
    main()
