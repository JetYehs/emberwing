extends Node2D
## The sunset backdrop: a fixed sky, drifting clouds and three parallax
## layers (mountains, distant castles, forest) that tile as they scroll.

const Config := preload("res://scripts/config.gd")

const SKY := preload("res://assets/backgrounds/sky.png")

## [path, scroll factor]: lower factors are farther away and move slower.
const LAYERS := [
	["res://assets/backgrounds/mountains.png", 0.12],
	["res://assets/backgrounds/castles.png", 0.25],
	["res://assets/backgrounds/forest.png", 0.5],
]
## [path, height on screen, scroll factor, starting x]
const CLOUDS := [
	["res://assets/backgrounds/cloud_1.png", 18, 0.08, 0.0],
	["res://assets/backgrounds/cloud_2.png", 44, 0.14, 61.0],
	["res://assets/backgrounds/cloud_3.png", 70, 0.05, 122.0],
]

var scroll := 0.0

var _layers: Array[Texture2D] = []
var _clouds: Array[Texture2D] = []


func _ready() -> void:
	for l in LAYERS:
		_layers.append(load(l[0]))
	for c in CLOUDS:
		_clouds.append(load(c[0]))


func advance(dx: float) -> void:
	scroll += dx
	queue_redraw()


func _draw() -> void:
	draw_texture(SKY, Vector2.ZERO)
	for i in _clouds.size():
		var tex := _clouds[i]
		var span := Config.W + tex.get_width() + 20.0
		var x := fposmod(CLOUDS[i][3] - Config.snap_scroll(scroll * CLOUDS[i][2]), span) - tex.get_width()
		draw_texture(tex, Vector2(x, CLOUDS[i][1]))
	for i in _layers.size():
		_draw_tiled(_layers[i], scroll * LAYERS[i][1])


func _draw_tiled(tex: Texture2D, offset: float) -> void:
	var w := tex.get_width()
	var x := -fposmod(Config.snap_scroll(offset), w)
	while x < Config.W:
		draw_texture(tex, Vector2(x, 0))
		x += w
