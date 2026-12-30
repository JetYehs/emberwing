extends Node2D
## Pairs of castle towers with a gap between them: they scroll left, count
## as a point once passed, and end the run when touched. The hanging top
## towers are the same art flipped upside down.

const Config := preload("res://scripts/config.gd")

const BODY := "res://assets/sprites/tower_body.png"
const CAP := "res://assets/sprites/tower_cap.png"

const GAP := 64.0                # vertical opening between towers
const SPACING := 86.0            # horizontal distance between tower pairs
const EDGE_MARGIN := 26.0        # keep gaps this far from the top and ground
const MAX_GAP_SHIFT := 70.0      # how far one gap can move from the last

## Each tower's "x" is a whole-pixel position along the ground, not on
## screen. Its screen x is that minus the ground's snapped scroll, so towers
## and ground step on exactly the same frames and never slide apart.
var _towers: Array[Dictionary] = []
var _scroll := 0.0
var _rng := RandomNumberGenerator.new()
var _body: Texture2D
var _body_flipped: Texture2D
var _cap: Texture2D
var _cap_flipped: Texture2D
var _body_w := 0
var _cap_w := 0
var _cap_h := 0


func _ready() -> void:
	_rng.randomize()
	var body := Config.load_image(BODY)
	var cap := Config.load_image(CAP)
	_body_w = body.get_width()
	_cap_w = cap.get_width()
	_cap_h = cap.get_height()
	_body = ImageTexture.create_from_image(body)
	body.flip_y()
	_body_flipped = ImageTexture.create_from_image(body)
	_cap = ImageTexture.create_from_image(cap)
	cap.flip_y()
	_cap_flipped = ImageTexture.create_from_image(cap)


func clear() -> void:
	_towers.clear()
	queue_redraw()


## scroll is the ground's scroll, so the towers stay locked to it.
func start(scroll: float) -> void:
	_scroll = scroll
	_spawn(_offset() + Config.W + 40.0)


## Scrolls the towers to match the ground's scroll; returns how many were
## passed this step. A tower counts once its right edge, battlements included,
## is left of clear_x (the left edge of the dragon's hitbox), so it can no
## longer be hit.
func advance(scroll: float, clear_x: float) -> int:
	_scroll = scroll
	var passed := 0
	var overhang := (_cap_w - _body_w) / 2
	for c in _towers:
		if not c["scored"] and _screen_x(c) - overhang + _cap_w <= clear_x:
			c["scored"] = true
			passed += 1
	while not _towers.is_empty() and _screen_x(_towers[0]) < -_cap_w:
		_towers.pop_front()
	if not _towers.is_empty():
		var last: Dictionary = _towers.back()
		if _screen_x(last) < Config.W - SPACING + _cap_w:
			_spawn(float(last["x"]) + SPACING)
	queue_redraw()
	return passed


## The ground's scroll, snapped the same way ground.gd does.
func _offset() -> float:
	return Config.snap_scroll(_scroll)


func _screen_x(c: Dictionary) -> float:
	return float(c["x"]) - _offset()


func hits(box: Rect2) -> bool:
	for c in _towers:
		for r in _rects(c):
			if box.intersects(r):
				return true
	return false


func _spawn(x: float) -> void:
	var lo := EDGE_MARGIN + GAP * 0.5
	var hi := Config.SKY_H - EDGE_MARGIN - GAP * 0.5
	var gy := _rng.randf_range(lo, hi)
	if not _towers.is_empty():
		var prev: float = _towers.back()["gap_y"]
		gy = clampf(gy, prev - MAX_GAP_SHIFT, prev + MAX_GAP_SHIFT)
	_towers.append({"x": roundf(x), "gap_y": gy, "scored": false})


func _edges(c: Dictionary) -> Vector3:
	# x, bottom of the top tower, top of the bottom tower; whole pixels.
	return Vector3(_screen_x(c), roundf(c["gap_y"] - GAP * 0.5), roundf(c["gap_y"] + GAP * 0.5))


func _rects(c: Dictionary) -> Array[Rect2]:
	var e := _edges(c)
	var overhang := (_cap_w - _body_w) / 2
	var rects: Array[Rect2] = [
		Rect2(e.x, -1000.0, _body_w, e.y + 1000.0),                 # top tower; no flying over it
		Rect2(e.x - overhang, e.y - _cap_h, _cap_w, _cap_h),        # its battlements
		Rect2(e.x - overhang, e.z, _cap_w, _cap_h),                 # bottom battlements
		Rect2(e.x, e.z, _body_w, Config.SKY_H - e.z),               # bottom tower
	]
	return rects


func _draw() -> void:
	var body_h := _body.get_height()
	var overhang := (_cap_w - _body_w) / 2
	for c in _towers:
		var e := _edges(c)
		var top_len := e.y - _cap_h
		if top_len > 0:
			draw_texture_rect_region(_body_flipped, Rect2(e.x, 0, _body_w, top_len), Rect2(0, body_h - top_len, _body_w, top_len))
		draw_texture(_cap_flipped, Vector2(e.x - overhang, e.y - _cap_h))
		var bot_len := Config.SKY_H - (e.z + _cap_h)
		if bot_len > 0:
			draw_texture_rect_region(_body, Rect2(e.x, e.z + _cap_h, _body_w, bot_len), Rect2(0, 0, _body_w, bot_len))
		draw_texture(_cap, Vector2(e.x - overhang, e.z))
