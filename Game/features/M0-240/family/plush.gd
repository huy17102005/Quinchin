extends Node2D
## Footprint at (0,0). The owner supplies velocity and optional facing.
const SHEET = preload("res://features/M0-240/family/family.png")
const NAMES = ["Lê","Dưa Hấu","Gấu Chuối","Cóc","Hổ Phú Quốc","Thỏ Anh","Pochita","Dudu","Thỏ Em","Chupachup","Capy Móc Khóa","Capy","Capy C2"]
const TOP = [42,32,46,40,41,46,36,39,35,37,23,36,23]
const WIDTH = [12,16,9,9,10,11,12,12,8,15,8,12,8]
@export_range(0,12) var member: int = 9
var facing := 0
var speed := 0.0
var age := 0.0
var stride := 0.0
var shadow_width := 0
@onready var body: Sprite2D = $Body
@onready var hat: Marker2D = $HatAnchor

func _ready() -> void:
	body.texture = SHEET
	show_member(member)

func show_member(index: int) -> void:
	assert(index >= 0 and index < NAMES.size())
	member = index
	age = float(index)*0.37
	stride = 0
	facing = 0
	speed = 0
	if is_node_ready():
		_process(0.0)

func airborne() -> bool:
	return member == 2 or member == 9

func drive(velocity: Vector2, look := Vector2.ZERO) -> void:
	speed = velocity.length()
	var dir := velocity if look.is_zero_approx() else look
	if not dir.is_zero_approx():
		if absf(dir.x) > absf(dir.y):
			facing = 1 if dir.x > 0 else 3
		else:
			facing = 0 if dir.y > 0 else 2

func _process(delta: float) -> void:
	age += delta
	var moving := speed > 0.01
	var period := 2.8 + (member % 4)*0.26
	var blink := fmod(age,period) < 0.14
	var frame_index := 1 if blink else 0
	var bounce := 0
	var hover := 0
	if airborne():
		hover = 8 + roundi(2.0*sin(age*2.4))
	if moving:
		stride = fmod(stride+delta*clampf(speed*0.15,6,17)*(1.23 if member == 8 else 1.0),8.0)
		frame_index = 2 + int(stride)
		var wave := sin(int(stride)*PI/4.0)
		bounce = roundi(2.0*wave) if airborne() else roundi(absf(wave)*2.0)
		if member == 8:
			bounce *= 2
	else:
		stride = 0
		if not airborne() and sin(age*2.65)>0.57:
			body.scale.y = 1.0 - 1.0/TOP[member]
		else:
			body.scale.y = 1.0
	if moving:
		body.scale.y = 1.0
	body.frame = member*40 + facing*10 + frame_index
	body.position = Vector2(0,-roundf(27*body.scale.y)-hover)
	hat.position = Vector2(0,-roundf(TOP[member]*body.scale.y)-hover-bounce)
	var radius := int(WIDTH[member])-roundi((hover+bounce)*0.42)
	if shadow_width != radius:
		shadow_width = radius
		queue_redraw()

func _draw() -> void:
	for i in range(-2,3):
		var half := shadow_width - (3 if abs(i)==2 else absi(i))
		draw_rect(Rect2(-half,i,2*half+1,1),Color(0.16,0.09,0.14,0.33))
