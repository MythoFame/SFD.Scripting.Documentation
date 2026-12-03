<div align="center">

[![Superfighters Deluxe Logo](https://raw.githubusercontent.com/MythoFame/.github/refs/heads/master/assets/SFD_titleLoop.gif)](https://store.steampowered.com/app/855860)

# Scripting Documentation

Script API and tutorials for Superfighters Deluxe, served as a GitHub Page

[![GitHub deployments](https://img.shields.io/github/deployments/MythoFame/SFD.Scripting.Documentation/github-pages)](https://github.com/MythoFame/SFD.Scripting.Documentation/deployments)

</div>

Both sections are the raw HTML **bundled with the game**:

| Section | Game source | Site path |
| ------- | ----------- | --------- |
| Script API (Doxygen) | `Content/Data/Misc/ScriptAPI/html/` | [`api/`](https://mythofame.github.io/SFD.Scripting.Documentation/api/) |
| Script Tutorials | `Content/Data/Misc/ScriptTutorials/` | [`tutorials/scripting_00_index.html`](https://mythofame.github.io/SFD.Scripting.Documentation/tutorials/scripting_00_index.html) |

The root [`index.html`](index.html) is hand-written (Bootstrap, follows your system
light/dark theme). The tutorials keep their game markup, but `just post` replaces
their stylesheet with the committed [`assets/tutorials.css`](assets/tutorials.css)
on every sync. Vendored [`assets/bootstrap.min.css`](assets/bootstrap.min.css)
(Bootstrap 5.3.9, MIT) styles both with no CDN needed, and vendored
highlight.js (`assets/highlight.min.js`, GitHub light/dark themes) highlights
every C# snippet — `just post` tags all `pre.nfo` blocks and injects the loader.
The Doxygen API keeps its light look by default; `post` appends the committed
[`assets/doxygen-dark.css`](assets/doxygen-dark.css) overlay to `api/doxygen.css`
inside a `prefers-color-scheme: dark` block, so dark mode follows the system.

## 🚀 Updating after a game patch

Syncing is manual: copy the bundled HTML over the site folders with [`just`](https://just.systems/).

```sh
# Sync on dev: copy, post-process, and commit api/ + tutorials/ if anything changed
# (defaults to ~/.local/share/Steam/...; override with SFD_DIR=/path/to/game,
#  e.g. the Flatpak location ~/.var/app/com.valvesoftware.Steam/.local/share/Steam/...)
just sync v=<x.y.z>

# Preview locally, then open both pages
just serve
# http://localhost:8000/ -> api/ + tutorials/

# Publish (Pages serves master)
git checkout master && git merge dev && git push
```
