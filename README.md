<div align="center">

<img src="docs/images/hero.png" alt="Emberwing: a little red dragon flying between castle towers at sunset" width="100%">

# Emberwing

**A one-tap arcade game about a little dragon weaving between castle towers.**

[![Play in your browser](https://img.shields.io/badge/%E2%96%B6%20Play-in%20your%20browser-f59a2a?style=for-the-badge)](https://jetyehs.github.io/emberwing/)

[![Godot 4.8](https://img.shields.io/badge/Godot-4.8-478cbf?logo=godotengine&logoColor=white)](https://godotengine.org)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

</div>

---

<table>
<tr>
<td width="300" valign="top">

<img src="docs/images/gameplay.gif" alt="Gameplay: the dragon flaps through nine pairs of towers, crashes, and sets a new best score" width="288">

</td>
<td valign="top">

## About

Tap to flap, and steer your dragon through the gaps between castle towers.
Each pair you clear is a point. The world speeds up as your score climbs, and
one touch of stone ends the run.

Emberwing is built in [Godot 4.8](https://godotengine.org) at a native
resolution of **144 × 256**, scaled up with crisp, whole-pixel scaling. It runs
in any modern browser, on desktop or phone, with nothing to install.

### Features

- **One-button play.** Tap, click or press a key; that's the whole control scheme.
- **Pixel art throughout.** A sunset sky, three layers of parallax scenery, and
  drifting clouds.
- **Smooth sprite rotation.** The dragon tilts nose-up and nose-down using the
  [RotSprite](https://en.wikipedia.org/wiki/Pixel-art_scaling_algorithm#RotSprite)
  method, so the pixel art stays clean at any angle.
- **Bitmap font with styles.** Gradients, outlines and drop shadows are
  generated at runtime from plain white glyph sheets.
- **Gets faster as you go.** Speed climbs with every point, up to a cap at 20.
- **Remembers your best score** between visits.
- **Plays the same at any frame rate**, from 30 Hz phones to 240 Hz monitors.

</td>
</tr>
</table>

## Screenshots

<img src="docs/images/screenshots.png" alt="The title screen, the dragon mid-flight between towers, and the game-over banner showing a new best score">

## How to play

| Action | Keyboard | Mouse | Touch |
|---|---|---|---|
| Start / flap | <kbd>Space</kbd> <kbd>↑</kbd> <kbd>W</kbd> <kbd>Enter</kbd> | Left click | Tap |
| Retry after a crash | Same as flap, once the banner has dropped | | |

Each flap gives a short burst of lift, and gravity takes over in between.
Stay off the ground, keep out of the stone, and see how far you can go.

## Running locally

**Requirements:** [Godot 4.8](https://godotengine.org/download) (the standard
build; .NET isn't needed).

1. Clone the repository:
   ```sh
   git clone https://github.com/JetYehs/emberwing.git
   ```
2. Open Godot, choose **Import**, and select `project.godot`.
3. Press <kbd>F5</kbd> to play.

### Building for the web

Install the Godot 4.8 export templates (**Editor → Manage Export Templates**),
then export with the included **Web** preset:

```sh
godot --headless --export-release "Web" docs/index.html
```

Or, in the editor: **Project → Export… → Web → Export Project**, which writes
to `docs/index.html` by default.

The page uses a custom HTML shell, `web/shell.html`, with a loading screen
drawn from the game's own art: the sunset scenery scrolling, the dragon
hovering, and the title banner over a pixel progress bar. The shell inlines
that art, so after editing any of it, rebuild the shell before exporting:

```sh
python3 web/build_shell.py
```

Edit `web/shell.src.html`, not `web/shell.html`, which is generated.

To try it, serve `docs/` with any static web server, for example
`python3 -m http.server -d docs`, and open the address it prints. Opening
`index.html` directly from disk won't work, because browsers block WebAssembly
loaded from `file://`.

## Deployment

The game is served by GitHub Pages straight from the `docs/` folder on `main`,
so **whatever is committed in `docs/` is what's live**. There's no build
service in between.

To publish a new version:

1. Export the game to `docs/index.html` (see [Building for the web](#building-for-the-web)).
2. Commit everything in `docs/` and push to `main`.

GitHub Pages redeploys within a minute or two, at
[jetyehs.github.io/emberwing](https://jetyehs.github.io/emberwing/).

**One-time setup for a fork:** in **Settings → Pages**, set **Source** to
**Deploy from a branch**, then pick branch **`main`** and folder **`/docs`**.

`docs/` also holds `.nojekyll`, which tells Pages to serve the files as they
are, and `.gdignore`, which keeps Godot from importing the exported files back
into the project.

The web export is tuned for static hosting and phones:

- **No-threads build.** GitHub Pages can't send the COOP/COEP headers that
  Godot's threaded web build needs, so the single-threaded variant is used.
- **Compatibility renderer** (WebGL 2), which every modern browser supports.
- **Page-resolution canvas.** The canvas renders at CSS resolution
  (`allow_hidpi=false`), and the browser enlarges it with
  `image-rendering: pixelated`. A phone with a 3× screen would otherwise
  redraw about 3 million pixels every frame for a 144 × 256 game.

## Project structure

```
emberwing/
├── assets/                 Pixel art: sprites, backgrounds, UI, fonts
│   └── README.md           Art guide: sizes, layouts and how to edit each file
├── scenes/
│   └── main.tscn           The game scene
├── scripts/
│   ├── main.gd             Game flow (title → playing → game over), input, scoring
│   ├── dragon.gd           Player physics, tilt and wing animation
│   ├── towers.gd           Tower spawning, scrolling, collision
│   ├── sky.gd              Sky, clouds and parallax layers
│   ├── ground.gd           Scrolling ground strip
│   ├── particles.gd        Wing puffs and embers
│   ├── menus.gd            Score, banners and screen flash
│   ├── save_data.gd        Best-score storage
│   ├── config.gd           Screen layout constants
│   └── lib/
│       ├── rotsprite.gd    Pixel-art rotation
│       └── pixel_font.gd   Bitmap text rendering
├── docs/                   Exported web build, served by GitHub Pages
│   └── images/             README art
├── web/
│   ├── shell.src.html      HTML page and loading screen for the web build
│   └── build_shell.py      Inlines the art into shell.html, the shell Godot uses
├── export_presets.cfg      Web export preset
└── project.godot
```

## Editing the art

Every image is a plain PNG at the game's native scale, ready to open in
[Aseprite](https://www.aseprite.org) or any pixel editor. Save over a file and
Godot picks up the change the next time you run the game.
[`assets/README.md`](assets/README.md) lists each file's size, sprite-sheet
layout, and the rules the game relies on, such as the dragon's pivot point and
which edges must tile seamlessly.

Gameplay tuning lives in constants at the top of each script, for example
gravity and flap strength in `dragon.gd`, gap size and spacing in `towers.gd`,
and speed in `main.gd`.

## License

Released under the [MIT License](LICENSE).
