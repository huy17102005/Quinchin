extends Node2D
## Visual only. The parent controls world position and collision.
## Local pivot (0,0) is the ground projection beneath the floating banana. Godot +Y is down.
const DIRS := [&"e", &"se", &"s", &"sw", &"w", &"nw", &"n", &"ne"]
const member := 2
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

func _follow_crown() -> void:
	var parts := String(sprite.animation).split("_")
	if parts.size()!=2:
		return
	var theta := (2-DIRS.find(StringName(parts[1]))) * PI/4.0
	var phase := sprite.frame * TAU/12.0
	var idle := parts[0]=="idle"
	var run := parts[0]=="run"
	var bob := floorf((2.1 if idle else (2.8 if run else 2.45))*sin(phase)+0.5)
	var drift := floorf((1.3 if idle else 2.0)*cos(phase)*cos(theta)+0.5)
	var lean := sin(theta)*(0.0 if idle else (7.0 if run else 3.5))+(1.7 if idle else 2.5)*sin(phase-0.7)*cos(theta)
	var bend := (1.6 if idle else 2.3)*cos(phase-0.35)
	var offsets := {"s":-1,"se":4,"e":9,"ne":9,"n":1,"nw":-9,"w":-9,"sw":-4}
	var dx := drift+floorf(lean*58.0/65.0+bend+0.5)+float(offsets[parts[1]])
	hat.position = Vector2(dx, -102+bob)
	$Shadow.scale = Vector2(0.8+0.05*sin(phase), 0.68)
