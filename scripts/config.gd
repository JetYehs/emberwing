extends RefCounted
## Screen layout shared by every part of the game. The game renders at this
## size and the window scales it up with crisp pixels (see project.godot).

const W := 144
const H := 256
const GROUND_H := 32
const SKY_H := H - GROUND_H

const PLAYER_X := 40.0


## Loads a PNG from the assets folder as an Image, for art that is processed
## at startup (rotated, flipped, cut into glyphs).
static func load_image(path: String) -> Image:
	var tex := load(path) as Texture2D
	assert(tex != null, "missing asset: " + path)
	var img := tex.get_image()
	img.convert(Image.FORMAT_RGBA8)
	return img
