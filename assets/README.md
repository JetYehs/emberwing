# Emberwing assets

Every image here is a plain PNG at the game's native resolution (the screen is
144×256), so you can open and edit it directly in Aseprite. Save over the same
file and Godot picks up the change the next time you run the game. Keep
transparent areas fully transparent: the game uses hard-edged pixels only.

If you change an image's size, the game adapts in most cases. The notes below
say where it doesn't.

## sprites/

| File | Size | Notes |
|---|---|---|
| `dragon.png` | 168×20 | A strip of 24×20 frames, left to right: **0–4** wing poses from fully raised to fully lowered, **5** blink, **6** crashed (X eyes). In Aseprite use *File → Import Sprite Sheet* with 24×20 cells to edit it as an animation, then export it back as a horizontal strip. Keep the body centred around pixel (12, 10) of each frame: the game tilts the dragon around that point. You can add frames to the end of the strip, but frames 0–6 keep the meanings above. |
| `tower_body.png` | 24×256 | The wall of a tower, read from the top down. The window near the top ends up just under the battlements. The hanging top towers use this image flipped upside down. |
| `tower_cap.png` | 30×10 | Battlements on top of each tower; also flipped for the top towers. It should be wider than the tower body by the same amount on each side. |
| `ground.png` | 16×32 | One tile of grass and dirt, repeated across the bottom of the screen. Make the left and right edges match so it tiles seamlessly. |

## backgrounds/

| File | Size | Notes |
|---|---|---|
| `sky.png` | 144×224 | The fixed sunset sky and sun behind everything. |
| `mountains.png`, `castles.png`, `forest.png` | 288×224 | Parallax layers, back to front, drawn over the sky and scrolled at different speeds. Anything above the silhouette must be transparent. Each one repeats horizontally, so its left and right edges must line up. |
| `cloud_1.png` – `cloud_3.png` | any | Clouds that drift slowly across the sky. Their heights and speeds are set in `scripts/sky.gd`. |

## ui/

| File | Notes |
|---|---|
| `banner_title.png`, `banner_game_over.png` | The purple castle banners for the menus. The rod overhangs the cloth by 4px on each side. The ropes and all the text are drawn by the game; their positions are in `scripts/menus.gd`. |

## fonts/

| File | Cell | Notes |
|---|---|---|
| `font_small.png` | 6×5 | Menu labels. |
| `font_big.png` | 9×9 | Title, headings and score. |

Each font is one row of cells holding these characters in order:

```
ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789!:.
```

Draw each glyph in **white**, starting at the left edge of its cell. The game
measures each glyph's width from its pixels and adds 1px of spacing. Text
colors, gradients, outlines and shadows are set in the `STYLES` table in
`scripts/lib/pixel_font.gd`, not in the image. Leave a cell empty to drop that
character.
