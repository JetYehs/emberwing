extends RefCounted
## Bitmap text from the font sheets in assets/fonts. Each sheet is a row of
## fixed-size cells, one per character in CHARS order; a glyph is drawn in
## white from the left edge of its cell, and its width is measured from the
## pixels. Colors, outline and drop shadow come from the styles below.

const OUTLINE := Color("1e1428")
const CHARS := "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789!:."

const FONTS := {
	"small": {"path": "res://assets/fonts/font_small.png", "cell": Vector2i(6, 5), "space": 2},
	"big": {"path": "res://assets/fonts/font_big.png", "cell": Vector2i(9, 9), "space": 3},
}

## colors: one per glyph row (the last repeats), for a vertical gradient.
## shadow: how many pixels the outline extends below, for a 3D look.
const STYLES := {
	"title": {"font": "big", "shadow": 2, "colors": ["fff4b8", "fff4b8", "ffe066", "ffe066", "ffc23a", "ffc23a", "f59a2a", "e8742a", "e8742a"]},
	"score": {"font": "big", "shadow": 1, "colors": ["ffffff", "ffffff", "fff1d6", "fff1d6", "fff1d6", "f2d6b0", "f2d6b0", "d9b48c", "d9b48c"]},
	"small": {"font": "small", "shadow": 0, "colors": ["fff1d6"]},
	"small_gold": {"font": "small", "shadow": 0, "colors": ["ffd35c"]},
	"small_blue": {"font": "small", "shadow": 0, "colors": ["8fe0ff"]},
}

var _glyphs := {}   # font name -> {char: Array of rows of bools}
var _cache := {}    # "style|text" -> Texture2D


func _init() -> void:
	for name in FONTS:
		_glyphs[name] = _read_sheet(FONTS[name])


## A texture of the text in the named style, cached after the first call.
func text(s: String, style: String) -> Texture2D:
	var key := style + "|" + s
	if not _cache.has(key):
		_cache[key] = ImageTexture.create_from_image(_render(s, style))
	return _cache[key]


func _read_sheet(font: Dictionary) -> Dictionary:
	var img := preload("res://scripts/config.gd").load_image(font["path"])
	var cell: Vector2i = font["cell"]
	var glyphs := {}
	for i in CHARS.length():
		var rows := []
		var width := 0
		for y in cell.y:
			var row := []
			for x in cell.x:
				var on := img.get_pixel(i * cell.x + x, y).a > 0.5
				row.append(on)
				if on:
					width = maxi(width, x + 1)
			rows.append(row)
		if width > 0:
			for y in rows.size():
				rows[y] = rows[y].slice(0, width)
			glyphs[CHARS[i]] = rows
	var blank := []
	for y in cell.y:
		var row := []
		row.resize(font["space"])
		row.fill(false)
		blank.append(row)
	glyphs[" "] = blank
	return glyphs


func _render(s: String, style_name: String) -> Image:
	var style: Dictionary = STYLES[style_name]
	var glyphs: Dictionary = _glyphs[style["font"]]
	var shadow: int = style["shadow"]
	var colors: Array = style["colors"]
	var gh: int = FONTS[style["font"]]["cell"].y
	var line := []
	var tw := 0
	for ch in s.to_upper():
		if glyphs.has(ch):
			line.append(glyphs[ch])
			tw += glyphs[ch][0].size() + 1
	tw = maxi(tw - 1, 1)
	var w := tw + 2
	var h := gh + 2 + shadow
	var lit := []
	for y in h:
		var row := []
		row.resize(w)
		row.fill(false)
		lit.append(row)
	var x0 := 1
	for g in line:
		for gy in gh:
			for gx in g[gy].size():
				if g[gy][gx]:
					lit[gy + 1][x0 + gx] = true
		x0 += g[0].size() + 1
	var img := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	for y in h:
		for x in w:
			if lit[y][x]:
				img.set_pixel(x, y, Color(colors[clampi(y - 1, 0, colors.size() - 1)]))
			elif _near(lit, w, h, x, y, shadow):
				img.set_pixel(x, y, OUTLINE)
	return img


func _near(lit: Array, w: int, h: int, x: int, y: int, shadow: int) -> bool:
	for dy in range(-1 - shadow, 2):
		for dx in range(-1, 2):
			var nx := x + dx
			var ny := y + dy
			if nx >= 0 and ny >= 0 and nx < w and ny < h and lit[ny][nx]:
				return true
	return false
