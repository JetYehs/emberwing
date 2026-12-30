# emberwing
flappy bird inspired game where you are a dragon trying to dodge castle towers.

## Play on the web

Every push to `main` exports the game with Godot 4.8 and deploys it to GitHub
Pages (see `.github/workflows/pages.yml`). One-time setup: in the repo's
**Settings → Pages**, set **Source** to **GitHub Actions**. The game is then at
`https://<owner>.github.io/emberwing/`.

To build locally, install Godot 4.8 with its export templates, then run
`godot --headless --export-release "Web" build/web/index.html` and serve
`build/web/` with any static web server.

The web build renders the page canvas at CSS resolution (`allow_hidpi=false`)
and lets the browser enlarge it with `image-rendering: pixelated`, so phones
don't redraw millions of device pixels each frame for a 144×256 game.
