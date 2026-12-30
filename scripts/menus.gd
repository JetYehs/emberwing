extends Node2D
## Everything drawn over the game: the score while flying, the white flash
## on a crash, and the purple castle banners that drop down from the top of
## the screen for the title and game-over menus.

const Config := preload("res://scripts/config.gd")
const PixelFont := preload("res://scripts/lib/pixel_font.gd")

const TITLE_BANNER := preload("res://assets/ui/banner_title.png")
const OVER_BANNER := preload("res://assets/ui/banner_game_over.png")

const BANNER_CLOTH_INSET := 4      # the rod overhangs the cloth by this much
const TITLE_Y := 8                 # where each banner comes to rest
const OVER_Y := 30
const DROP_TIME := 0.55
const LIFT_TIME := 0.3
const OVER_DELAY := 0.35           # pause after a crash before the banner drops
const BOUNCE := 1.9                # overshoot of the drop; 0 for none
const ROPE := Color("c9a46a")
const DIVIDER := Color("c9892b")

enum Screen { TITLE, PLAYING, GAME_OVER }

var screen: Screen = Screen.TITLE
var score := 0
var best := 0
var new_best := false

var _time := 0.0       # since the screen changed
var _t := 0.0          # overall, for blinking
var _flash := 0.0
var _font: PixelFont


func _ready() -> void:
	_font = PixelFont.new()


func show_screen(s: Screen) -> void:
	screen = s
	_time = 0.0
	if s == Screen.GAME_OVER:
		_flash = 1.0


## True once the game-over banner has finished dropping.
func game_over_settled() -> bool:
	return screen == Screen.GAME_OVER and _time > OVER_DELAY + DROP_TIME


func step(delta: float) -> void:
	_time += delta
	_t += delta
	_flash = maxf(_flash - delta * 4.0, 0.0)
	queue_redraw()


func _draw() -> void:
	if _flash > 0.0:
		draw_rect(Rect2(0, 0, Config.W, Config.H), Color(1, 1, 1, _flash * 0.6))
	var cx := Config.W / 2
	var blink_on := int(_t * 2.5) % 2 == 0
	match screen:
		Screen.TITLE:
			_draw_title(_drop_y(TITLE_Y, TITLE_BANNER.get_height(), _time))
			if _time > DROP_TIME and blink_on:
				_centered("TAP TO FLY", "small", cx, 150)
		Screen.PLAYING:
			if _time < LIFT_TIME:  # the title banner is pulled back up
				var k := _time / LIFT_TIME
				_draw_title(roundi(lerpf(TITLE_Y, -TITLE_BANNER.get_height() - 4, k * k)))
			_centered(str(score), "score", cx, 12)
		Screen.GAME_OVER:
			var drop_t := _time - OVER_DELAY
			if drop_t < 0.0:
				_centered(str(score), "score", cx, 12)
			else:
				_draw_game_over(_drop_y(OVER_Y, OVER_BANNER.get_height(), drop_t))
				if game_over_settled() and blink_on:
					_centered("TAP TO RETRY", "small", cx, OVER_Y + OVER_BANNER.get_height() + 8)


func _draw_title(y: int) -> void:
	var cloth := _draw_banner(TITLE_BANNER, y)
	_centered("EMBERWING", "title", Config.W / 2, cloth.y + 12)
	if best > 0:
		_centered("BEST %d" % best, "small_gold", Config.W / 2, cloth.y + 30)


func _draw_game_over(y: int) -> void:
	var cloth := _draw_banner(OVER_BANNER, y)
	var cloth_w := OVER_BANNER.get_width() - BANNER_CLOTH_INSET * 2
	var left := cloth.x + 10
	var right := cloth.x + cloth_w - 10
	_centered("GAME OVER", "title", Config.W / 2, cloth.y + 10)
	draw_rect(Rect2(cloth.x + 12, cloth.y + 29, cloth_w - 24, 1), DIVIDER)
	draw_texture(_font.text("SCORE", "small"), Vector2(left, cloth.y + 38))
	_right_aligned(str(score), "score", right, cloth.y + 35)
	draw_texture(_font.text("BEST", "small"), Vector2(left, cloth.y + 57))
	_right_aligned(str(best), "score", right, cloth.y + 54)
	if new_best:
		_centered("NEW BEST!", "small_blue", Config.W / 2, cloth.y + 67)


## Draws a banner hanging on two ropes from the top of the screen; returns
## the top-left of its cloth, for laying out what is written on it.
func _draw_banner(tex: Texture2D, y: int) -> Vector2i:
	var x := Config.W / 2 - tex.get_width() / 2
	if y > 0:
		for rx in [x + 6, x + tex.get_width() - 7]:
			draw_rect(Rect2(rx, 0, 1, y + 1), ROPE)
	draw_texture(tex, Vector2(x, y))
	return Vector2i(x + BANNER_CLOTH_INSET, y)


func _drop_y(target: int, height: int, t: float) -> int:
	var u := clampf(t / DROP_TIME, 0.0, 1.0) - 1.0
	var k := 1.0 + (BOUNCE + 1.0) * u * u * u + BOUNCE * u * u   # ease out with overshoot
	return roundi(lerpf(-height - 4, target, k))


func _centered(s: String, style: String, center_x: int, y: int) -> void:
	var tex := _font.text(s, style)
	draw_texture(tex, Vector2(center_x - tex.get_width() / 2, y))


func _right_aligned(s: String, style: String, right: int, y: int) -> void:
	var tex := _font.text(s, style)
	draw_texture(tex, Vector2(right - tex.get_width(), y))
