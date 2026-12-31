extends Node2D
## Visual only. The parent controls world position and collision.
## Local pivot (0,0) is the ground between the feet. Godot +Y is down.
const DIRS := [&"e", &"se", &"s", &"sw", &"w", &"nw", &"n", &"ne"]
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
		var keep_phase := moving and gait != &"idle"
		sprite.play(clip)
		if keep_phase:
			sprite.set_frame_and_progress(old_frame, progress)
		else:
			sprite.set_frame_and_progress(0, 0.0)
	gait = next

## Feed actual local velocity in unscaled sprite pixels/s after collisions.
func set_velocity(v: Vector2, running := false) -> void:
	set_motion(v, running, v.length() / (RUN_SPEED if running else WALK_SPEED))

func face(v: Vector2) -> void:
	if v.is_finite() and not v.is_zero_approx():
		facing = direction(v)
	set_motion(Vector2.ZERO)
