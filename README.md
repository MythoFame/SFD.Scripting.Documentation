<div align="center">

[![Superfighters Deluxe Logo](https://raw.githubusercontent.com/MythoFame/.github/refs/heads/master/assets/SFD_titleLoop.gif)](https://store.steampowered.com/app/855860)

# Scripting Documentation

Script API and tutorials for Superfighters Deluxe, served as a GitHub Page

</div>

Live site: `https://mythofame.github.io/SFD.Scripting.Documentation/`

Both sections are the raw HTML **bundled with the game** — this repo cannot generate
them because the Script API is proprietary and the .NET reference docs are not available:

| Section | Game source | Site path |
| ------- | ----------- | --------- |
| Script API (Doxygen) | `Content/Data/Misc/ScriptAPI/html/` | [`api/`](https://mythofame.github.io/SFD.Scripting.Documentation/api/) |
| Script Tutorials | `Content/Data/Misc/ScriptTutorials/` | [`tutorials/scripting_00_index.html`](https://mythofame.github.io/SFD.Scripting.Documentation/tutorials/scripting_00_index.html) |

The root [`index.html`](index.html) is the only hand-written page; it just links to both
sections. An empty [`.nojekyll`](.nojekyll) file disables Jekyll so Doxygen's files are
served verbatim.

## 🚀 Updating after a game patch

Syncing is manual: copy the bundled HTML over the site folders with [`just`](https://just.systems/).

```sh
# 1. Work on dev
git checkout dev

# 2. Copy both sections from your install
#    (defaults to ~/.local/share/Steam/...; override with SFD_DIR=/path/to/game,
#     e.g. the Flatpak location ~/.var/app/com.valvesoftware.Steam/.local/share/Steam/...)
just sync

# 3. Preview locally, then open both pages
just serve
# http://localhost:8000/ -> api/ + tutorials/

# 4. Commit and publish (Pages serves master)
git add api tutorials
git commit -m "docs: sync with game version <x.y.z>"
git checkout master && git merge dev && git push
```

Single-section recipes:

```sh
just sync-api        # only the Doxygen API
just sync-tutorials  # only the tutorials
just clean           # remove ./api ./tutorials (re-run just sync to restore)
SFD_DIR="/path/to/Superfighters Deluxe" just sync  # custom install location
```

Sync uses `rsync -a --delete`, so `./api/` and `./tutorials/` end up as **exact mirrors**
of the game folders — pages removed by an update disappear instead of lingering as stale
docs. Each recipe aborts if the source folder is missing or empty, so a bad `SFD_DIR`
can't wipe the site copy.

## 🌿 Branches

| Branch | Purpose |
| ------ | ------- |
| `master` | Served by GitHub Pages. Only merges from `dev`. |
| `dev` | Integration branch: sync, preview and stage updates here. |

To enable Pages: `Repo > Settings > Pages > Source: Deploy from a branch > master / (root)`.
