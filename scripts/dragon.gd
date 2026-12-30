extends Node2D
## The player: a little dragon that flaps upward and falls under gravity.
## Its frames come from assets/sprites/dragon.png and are pre-rotated at
## startup for the slight nose-up / nose-down tilt.

const Config := preload("res://scripts/config.gd")
const RotSprite := preload("res://scripts/lib/rotsprite.gd")

const SHEET := "res://assets/sprites/dragon.png"
const FRAME := Vector2i(24, 20)
const PIVOT := Vector2(12, 10)       # centre of the body within a frame
const ROTATED_SIZE := 32
const POSES := 5                     # frames 0-4: wings raised to lowered
const BLINK_FRAME := 5
const DEAD_FRAME := 6

const GRAVITY := 540.0
const FLAP_VELOCITY := -170.0
const MAX_FALL := 300.0
const HITBOX := Vector2(12, 10)      # smaller than the sprite, to be forgiving
const FLOOR_Y := Config.SKY_H - 9.0  # resting height on the ground

# A slight tilt: nose up after a flap, easing nose down while falling.
const TILT_UP := -12.0
const TILT_DOWN := 18.0
const TILT_STEP := 3.0               # sprites are pre-rotated in these steps
const TILT_HOLD := 0.3               # seconds the nose stays up after a flap
const TILT_UP_SPEED := 240.0         # degrees per second
const TILT_DOWN_SPEED := 90.0

# Wing beat: pose indices, raised to lowered and back.
const WING_CYCLE := [0, 1, 2, 3, 4, 3, 2, 1]

enum Mode { HOVER, FLY, DEAD }

var mode: Mode = Mode.HOVER
var vel := 0.0
var tilt := 0.0
var since_flap := 10.0
var wing_anim := 0.0
var t := 0.0
var y := 0.0

var _angles: Array[float] = []
var _frames := []            # [frame][angle] -> Texture2D


func _ready() -> void:
	var a := TILT_UP
	while a <= TILT_DOWN + 0.01:
		_angles.append(a)
		a += TILT_STEP
	var sheet := Config.load_image(SHEET)
	for f in sheet.get_width() / FRAME.x:
		var big := RotSprite.upscale8(sheet.get_region(Rect2i(f * FRAME.x, 0, FRAME.x, FRAME.y)))
		var row: Array[Texture2D] = []
		for angle in _angles:
			row.append(ImageTexture.create_from_image(RotSprite.rotate(big, PIVOT, angle, ROTATED_SIZE)))
		_frames.append(row)
	reset()


func reset() -> void:
	mode = Mode.HOVER
	y = Config.SKY_H * 0.42
	vel = 0.0
	tilt = 0.0


## Flaps upward; returns where the mouth is, for spawning embers.
func flap() -> Vector2:
	mode = Mode.FLY
	vel = FLAP_VELOCITY
	since_flap = 0.0
	wing_anim = 0.0  # restart the beat from wings-up, for a full downstroke
	return position + Vector2(10, -2).rotated(deg_to_rad(tilt))


func die() -> void:
	mode = Mode.DEAD
	vel = maxf(vel, 0.0)


func hitbox() -> Rect2:
	return Rect2(Vector2(Config.PLAYER_X, _shown_y()) - HITBOX * 0.5, HITBOX)


## The height the dragon is drawn at: y in SCROLL_STEP jumps, counted up from
## the ground so it still rests exactly on it.
func _shown_y() -> float:
	return FLOOR_Y - Config.snap_scroll(FLOOR_Y - y)


## Advances the dragon; returns true the moment it hits the ground in flight.
func step(delta: float) -> bool:
	t += delta
	since_flap += delta
	var landed := false
	match mode:
		Mode.HOVER:
			y = Config.SKY_H * 0.42 + sin(t * 3.0) * 4.0
			wing_anim += 10.0 * delta
		Mode.FLY:
			landed = _fall(delta)
			if since_flap < TILT_HOLD:
				tilt = move_toward(tilt, TILT_UP, TILT_UP_SPEED * delta)
			else:
				tilt = move_toward(tilt, TILT_DOWN, TILT_DOWN_SPEED * delta)
			wing_anim += (26.0 if since_flap < 0.3 else 11.0) * delta
		Mode.DEAD:
			_fall(delta)
			tilt = move_toward(tilt, TILT_DOWN, TILT_UP_SPEED * delta)
	position = Vector2(roundf(Config.PLAYER_X), _shown_y())
	queue_redraw()
	return landed


func _fall(delta: float) -> bool:
	# Move by the average speed over the step, so a flap rises the same
	# height at any frame rate.
	var new_vel := minf(vel + GRAVITY * delta, MAX_FALL)
	y += (vel + new_vel) * 0.5 * delta
	vel = new_vel
	if y < 6.0:
		y = 6.0
		vel = 0.0
	if y >= FLOOR_Y:
		y = FLOOR_Y
		vel = 0.0
		return true
	return false


func _draw() -> void:
	var frame: int
	match mode:
		Mode.DEAD:
			frame = DEAD_FRAME
		Mode.HOVER when fmod(t, 3.2) < 0.14:
			frame = BLINK_FRAME
		_:
			frame = WING_CYCLE[int(wing_anim) % WING_CYCLE.size()]
			if mode == Mode.FLY and vel > 200.0:
				frame = 1  # gliding with wings held up while falling fast
	var angle_i := clampi(roundi((tilt - TILT_UP) / TILT_STEP), 0, _angles.size() - 1)
	var half := ROTATED_SIZE / 2
	draw_texture(_frames[frame][angle_i], Vector2(-half, -half))
