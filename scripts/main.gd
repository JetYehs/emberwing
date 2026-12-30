extends Node2D
## Emberwing: tap, click or press Space to flap your little dragon through
## the gaps between castle towers. This script runs the game's flow (title,
## playing, game over), input and scoring; each part of the scene has its
## own script under scripts/.

const SaveData := preload("res://scripts/save_data.gd")
const Menus := preload("res://scripts/menus.gd")

const BASE_SPEED := 52.0
const MAX_SPEED_BONUS := 30.0    # speed added as the score climbs
const SPEED_PER_POINT := 1.5
const SHAKE := 3.0               # pixels of screen shake on a crash

enum State { READY, PLAYING, DEAD }

const FLAP_KEYS := [KEY_SPACE, KEY_UP, KEY_W, KEY_ENTER]

var state: State = State.READY
var score := 0
var best := 0
var shake := 0.0
var _rng := RandomNumberGenerator.new()

@onready var world: Node2D = $World
@onready var sky: Node2D = $World/Sky
@onready var towers: Node2D = $World/Towers
@onready var particles: Node2D = $World/Particles
@onready var dragon: Node2D = $World/Dragon
@onready var ground: Node2D = $World/Ground
@onready var menus: Node2D = $Menus


func _ready() -> void:
	_rng.randomize()
	best = SaveData.load_best()
	_reset()


func _reset() -> void:
	state = State.READY
	score = 0
	towers.clear()
	particles.clear()
	dragon.reset()
	menus.score = 0
	menus.best = best
	menus.new_best = false
	menus.show_screen(Menus.Screen.TITLE)


func _speed() -> float:
	return BASE_SPEED + minf(score * SPEED_PER_POINT, MAX_SPEED_BONUS)


func _unhandled_input(event: InputEvent) -> void:
	var mb := event as InputEventMouseButton
	var key := event as InputEventKey
	var pressed := false
	if mb:
		pressed = mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT
	elif key:
		pressed = key.pressed and not key.echo and key.keycode in FLAP_KEYS
	if pressed:
		_on_tap()
		get_viewport().set_input_as_handled()


func _on_tap() -> void:
	match state:
		State.READY:
			state = State.PLAYING
			towers.start(ground.scroll)
			menus.show_screen(Menus.Screen.PLAYING)
			_flap()
		State.PLAYING:
			_flap()
		State.DEAD:
			if menus.game_over_settled():
				_reset()


func _flap() -> void:
	var mouth: Vector2 = dragon.flap()
	particles.flap_burst(dragon.position, mouth)


func _process(delta: float) -> void:
	var dx := _speed() * delta if state != State.DEAD else 0.0
	sky.advance(dx)
	ground.advance(dx)
	particles.step(delta, dx)
	var landed: bool = dragon.step(delta)
	if state == State.PLAYING:
		var passed: int = towers.advance(ground.scroll, dragon.hitbox().position.x)
		if passed > 0:
			score += passed
			menus.score = score
		if landed or towers.hits(dragon.hitbox()):
			_die()
	menus.step(delta)
	shake = maxf(shake - delta * 12.0, 0.0)
	var s := roundi(shake)
	world.position = Vector2(_rng.randi_range(-s, s), _rng.randi_range(-s, s))


func _die() -> void:
	state = State.DEAD
	dragon.die()
	shake = SHAKE
	if score > best:
		best = score
		menus.new_best = true
		SaveData.save_best(best)
	menus.best = best
	menus.show_screen(Menus.Screen.GAME_OVER)
