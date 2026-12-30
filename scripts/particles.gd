extends Node2D
## Tiny square particles: puffs of air under the wings and embers from the
## dragon's mouth. They shrink from 2px to 1px instead of fading, to stay
## crisp pixels.

const Config := preload("res://scripts/config.gd")

const CREAM := Color("fff1d6")
const EMBERS := [Color("ffd35c"), Color("f3703c")]

var _parts: Array[Dictionary] = []
var _rng := RandomNumberGenerator.new()


func clear() -> void:
	_parts.clear()


## The burst for one flap: air pushed down from the wings, embers from the mouth.
func flap_burst(body: Vector2, mouth: Vector2) -> void:
	for i in 3:
		_emit(body + Vector2(-4, 6), Vector2(_rng.randf_range(-30, -10), _rng.randf_range(10, 30)), 0.35, CREAM)
	var dir := (mouth - body).normalized()
	for i in 2:
		_emit(mouth, dir * _rng.randf_range(25, 45) + Vector2(0, _rng.randf_range(-8, 8)), 0.3, EMBERS[i])


## Moves the particles; drift is how far the world scrolled left this step.
func step(delta: float, drift: float) -> void:
	for p in _parts:
		p["life"] = float(p["life"]) - delta
		p["p"] = p["p"] + p["v"] * delta - Vector2(drift, 0.0)
	for i in range(_parts.size() - 1, -1, -1):
		if _parts[i]["life"] <= 0.0:
			_parts.remove_at(i)
	queue_redraw()


func _emit(p: Vector2, v: Vector2, life: float, color: Color) -> void:
	_parts.append({"p": p, "v": v, "life": life, "max": life, "color": color})


func _draw() -> void:
	for p in _parts:
		var size := 2.0 if p["life"] / p["max"] > 0.5 else 1.0
		draw_rect(Rect2(Config.snap_pos(p["p"]), Vector2(size, size)), p["color"])
