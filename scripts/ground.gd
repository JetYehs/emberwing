extends Node2D
## The scrolling strip of grass and dirt along the bottom of the screen.

const Config := preload("res://scripts/config.gd")

const TILE := preload("res://assets/sprites/ground.png")

var scroll := 0.0


func advance(dx: float) -> void:
	scroll += dx
	queue_redraw()


func _draw() -> void:
	var w := TILE.get_width()
	var x := -fposmod(Config.snap_scroll(scroll), w)
	while x < Config.W:
		draw_texture(TILE, Vector2(x, Config.SKY_H))
		x += w
