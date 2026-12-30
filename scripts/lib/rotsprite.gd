extends RefCounted
## Rotates pixel art without breaking it up (the RotSprite method): the sprite
## is enlarged 8x with Scale2x, which smooths diagonals but keeps the palette,
## then sampled back down at the rotated angle, one sample per pixel.


## Enlarges a sprite 8x (Scale2x three times). Do this once per sprite, then
## call rotate() for each angle.
static func upscale8(img: Image) -> Image:
	var out := img
	for i in 3:
		out = _scale2x(out)
	return out


## Samples an 8x-enlarged sprite rotated by angle_deg (clockwise) about pivot
## (in original pixels) into a size x size image centred on the pivot.
static func rotate(big: Image, pivot: Vector2, angle_deg: float, size: int) -> Image:
	var out := Image.create_empty(size, size, false, Image.FORMAT_RGBA8)
	var r := deg_to_rad(-angle_deg)
	var c := cos(r)
	var s := sin(r)
	var half := size * 0.5
	for oy in size:
		for ox in size:
			var dx := ox + 0.5 - half
			var dy := oy + 0.5 - half
			var sx := int(floor((dx * c - dy * s + pivot.x) * 8.0))
			var sy := int(floor((dx * s + dy * c + pivot.y) * 8.0))
			var col := _px(big, sx, sy)
			if col.a > 0.5:
				out.set_pixel(ox, oy, col)
	return out


static func _px(img: Image, x: int, y: int) -> Color:
	if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height():
		return Color(0, 0, 0, 0)
	return img.get_pixel(x, y)


static func _scale2x(src: Image) -> Image:
	var w := src.get_width()
	var h := src.get_height()
	var dst := Image.create_empty(w * 2, h * 2, false, Image.FORMAT_RGBA8)
	for y in h:
		for x in w:
			var p := _px(src, x, y)
			var a := _px(src, x, y - 1)
			var b := _px(src, x + 1, y)
			var c := _px(src, x - 1, y)
			var d := _px(src, x, y + 1)
			dst.set_pixel(2 * x, 2 * y, a if (c == a and c != d and a != b) else p)
			dst.set_pixel(2 * x + 1, 2 * y, b if (a == b and a != c and b != d) else p)
			dst.set_pixel(2 * x, 2 * y + 1, c if (d == c and d != b and c != a) else p)
			dst.set_pixel(2 * x + 1, 2 * y + 1, d if (b == d and b != a and d != c) else p)
	return dst
