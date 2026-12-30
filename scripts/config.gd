extends RefCounted
## Screen layout shared by every part of the game. The game renders at this
## size and the window scales it up with crisp pixels (see project.godot).

const W := 144
const H := 256
const GROUND_H := 32
const SKY_H := H - GROUND_H

const PLAYER_X := 40.0

## Everything that moves (ground, towers, sky layers, clouds, the dragon,
## particles) moves in jumps of this many pixels instead of one, for a
## choppier, chunkier look.
const SCROLL_STEP := 3.0


## Snaps a scroll distance down to a whole number of SCROLL_STEP jumps.
static func snap_scroll(v: float) -> float:
	return floorf(v / SCROLL_STEP) * SCROLL_STEP


## Snaps a screen position to the SCROLL_STEP grid.
static func snap_pos(p: Vector2) -> Vector2:
	return (p / SCROLL_STEP).floor() * SCROLL_STEP


## Loads a PNG from the assets folder as an Image, for art that is processed
## at startup (rotated, flipped, cut into glyphs).
static func load_image(path: String) -> Image:
	var tex := load(path) as Texture2D
	assert(tex != null, "missing asset: " + path)
	var img := tex.get_image()
	img.convert(Image.FORMAT_RGBA8)
	return img
