extends Node2D
## Visual only. The parent controls world position and collision.
## Local pivot (0,0) is the ground between the feet. Godot +Y is down.
const DIRS := [&"e", &"se", &"s", &"sw", &"w", &"nw", &"n", &"ne"]
const member := 9
const WALK_SPEED := 32.0
const RUN_SPEED := 120.0
@onready var sprite: AnimatedSprite2D = $Body
var facing: StringName = &"s"
var gait: StringName = &"idle"

static func direction(v: Vector2) -> StringName:
	return DIRS[posmod(roundi(v.angle() / (PI / 4.0)), 8)]

## Feed a direction (not displacement). Rate 1 plays the authored cadence.
func set_motion(input: Vector2, running := false, rate := 1.0) -> void:
	var moving := input.is_finite() and input.length_squared() >= 0.0001 and is_finite(rate) and rate > 0
	if moving:
		facing = direction(input)
	var next: StringName = (&"run" if running else &"walk") if moving else &"idle"
	var clip := StringName("%s_%s" % [next, facing])
	sprite.speed_scale = clampf(rate, 0.05, 4.0) if moving else 1.0
	if clip != sprite.animation or not sprite.is_playing():
		var old_frame := sprite.frame
		var progress := sprite.frame_progress
		var keep_phase := gait == next or (moving and gait != &"idle")
		sprite.play(clip)
		if keep_phase:
			sprite.set_frame_and_progress(old_frame, progress)
		else:
			sprite.set_frame_and_progress(0, 0.0)
	gait = next

## Feed actual local velocity in parent units/s after collisions.
func set_velocity(v: Vector2, running := false) -> void:
	set_motion(v, running, v.length() / _speed(running))

func face(v: Vector2) -> void:
	if v.is_finite() and not v.is_zero_approx():
		facing = direction(v)
	set_motion(Vector2.ZERO)

## Compatibility with the family controller. Velocity is in local units/second.
## The marker alone is provided. No accessory is equipped.
@export var run_threshold := 76.0
@onready var hat: Marker2D = $HatAnchor

func _ready() -> void:
	sprite.frame_changed.connect(_follow_crown)
	sprite.animation_changed.connect(_follow_crown)
	_follow_crown()

func drive(velocity: Vector2, look := Vector2.ZERO) -> void:
	var speed := velocity.length()
	if not velocity.is_finite() or speed < 0.01:
		face(look)
		return
	var aim: Vector2 = velocity if look.is_zero_approx() or not look.is_finite() else look
	var running := speed >= run_threshold * absf(scale.x)
	set_motion(aim,running,speed / _speed(running))


func _speed(running: bool) -> float:
	return maxf(0.001,absf(scale.x)) * (RUN_SPEED if running else WALK_SPEED)


func airborne() -> bool:
	return true

# Per-frame height in the sprite, independent of the floor position.
func _follow_crown() -> void:
	var parts := String(sprite.animation).split("_")
	if parts.size()!=2:
		return
	var theta := (2-DIRS.find(StringName(parts[1]))) * PI/4.0
	var phase := sprite.frame * TAU/12.0
	var idle := parts[0]=="idle"
	var run := parts[0]=="run"
	var sway := sin(phase-0.45)
	var bob := roundf((1.55 if idle else (3.95 if run else 2.85))*cos(phase)) + (1 if run else 0)
	var lean := (0.015 if idle else (0.079 if run else 0.048))*sway*cos(theta) + sin(theta)*(0.012 if idle else (0.135 if run else 0.07))
	var shift := roundf(cos(theta)*sway*(0.65 if idle else 1.25))
	hat.position = Vector2(shift+roundf(36.0*sin(lean)), -86-bob)
	$Shadow.scale.x = (1.5-0.8*absf(sin(theta)))*(1.0-0.021*bob)
