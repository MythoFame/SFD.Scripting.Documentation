<div align="center">

[![Superfighters Deluxe Logo](https://raw.githubusercontent.com/MythoFame/.github/refs/heads/master/assets/SFD_titleLoop.gif)](https://store.steampowered.com/app/855860)

# Scripting Documentation

Script API and tutorials for Superfighters Deluxe, served as a GitHub Page

</div>

Both sections are the raw HTML **bundled with the game**:

| Section | Game source | Site path |
| ------- | ----------- | --------- |
| Script API (Doxygen) | `Content/Data/Misc/ScriptAPI/html/` | [`api/`](https://mythofame.github.io/SFD.Scripting.Documentation/api/) |
| Script Tutorials | `Content/Data/Misc/ScriptTutorials/` | [`tutorials/scripting_00_index.html`](https://mythofame.github.io/SFD.Scripting.Documentation/tutorials/scripting_00_index.html) |

The root [`index.html`](index.html) is the only hand-written page; it just links to both sections.

## 🚀 Updating after a game patch

Syncing is manual: copy the bundled HTML over the site folders with [`just`](https://just.systems/).

```sh
# Sync on dev and commit api/ + tutorials/ if anything changed
# (defaults to ~/.local/share/Steam/...; override with SFD_DIR=/path/to/game,
#  e.g. the Flatpak location ~/.var/app/com.valvesoftware.Steam/.local/share/Steam/...)
just sync-commit v=<x.y.z>

# Preview locally, then open both pages
just serve
# http://localhost:8000/ -> api/ + tutorials/

# Publish (Pages serves master)
git checkout master && git merge dev && git push
```

Single-section recipes:

```sh
just sync-api        # only the Doxygen API
just sync-tutorials  # only the tutorials
just clean           # remove ./api ./tutorials (re-run just sync to restore)
SFD_DIR="/path/to/Superfighters Deluxe" just sync  # custom install location
```
