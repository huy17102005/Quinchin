extends RefCounted
# Bindings have stable IDs independent of their Vietnamese labels.
const ROWS=[
	["west","Đi trái",KEY_A,-1],["east","Đi phải",KEY_D,-1],
	["north","Đi lên",KEY_W,-1],["south","Đi xuống",KEY_S,-1],
	["act","Tương tác",KEY_E,0],["use","Dùng / đánh",-1,2],
	["dash","Lướt",KEY_SPACE,1],["draw","Rút / cất kiếm",KEY_Q,3],
	["prev","Trước / chiêu 1",KEY_Z,9],["next","Sau / chiêu 2",KEY_C,10],
	["wheel","Vòng chọn / đỡ",KEY_TAB,20],["lock","Khóa hướng",-2,8],
	["skill","Chiêu vũ khí",KEY_R,21],["potion","Thuốc",KEY_1,11],
	["order","Ra lệnh",KEY_2,12],["first","Chiêu con 1",KEY_3,13],
	["second","Chiêu con 2",KEY_4,14],["map","Bản đồ",KEY_M,4],
	["pack","Túi đồ",KEY_I,6],["hud","Ẩn giao diện",KEY_H,7]]
const BUTTONS={0:"A",1:"B",2:"X",3:"Y",4:"View",6:"Menu",7:"LS",8:"RS",9:"LB",10:"RB",11:"D trên",12:"D dưới",13:"D trái",14:"D phải",20:"LT",21:"RT"}
var keys=[]
var pad=[]
var active=false
var device=0

func reset(cfg=null):
	keys.clear()
	pad.clear()
	for row in ROWS:
		keys.append(cfg.get_value("key",row[0],row[2]) if cfg else row[2])
		pad.append(cfg.get_value("pad",row[0],row[3]) if cfg else row[3])
	refresh()

func save(cfg):
	for i in ROWS.size():
		cfg.set_value("key",ROWS[i][0],keys[i])
		cfg.set_value("pad",ROWS[i][0],pad[i])

func change(index,controller,code):
	var list=pad if controller else keys
	if controller and (index<4 or not BUTTONS.has(code)): return false
	if not controller and code in [0,KEY_ESCAPE,KEY_F10]: return false
	var old=list.find(code)
	if old>=0: list[old]=list[index]
	list[index]=code
	refresh()
	return true

func refresh():
	for i in ROWS.size():
		var id="qc_"+ROWS[i][0]
		if not InputMap.has_action(id): InputMap.add_action(id,.28)
		InputMap.action_erase_events(id)
		var k
		if keys[i]<0:
			k=InputEventMouseButton.new()
			k.button_index=-keys[i]
		else:
			k=InputEventKey.new()
			k.keycode=keys[i]
		InputMap.action_add_event(id,k)
		var j
		if i<4 or pad[i]>=20:
			j=InputEventJoypadMotion.new()
			j.axis=(0 if i<2 else 1) if i<4 else pad[i]-16
			j.axis_value=-1.0 if i in [0,2] else 1.0
		else:
			j=InputEventJoypadButton.new()
			j.button_index=pad[i]
		j.device=-1
		InputMap.action_add_event(id,j)

func label(i,controller):
	if controller: return BUTTONS.get(pad[i],"Cần trái")
	if keys[i]<0: return ["","Chuột T","Chuột P","Chuột giữa"][-keys[i]]
	return OS.get_keycode_string(keys[i])

func hint(id):
	for i in ROWS.size():
		if ROWS[i][0]==id: return label(i,active)
	return ""

func detect(e):
	if e is InputEventJoypadButton or (e is InputEventJoypadMotion and abs(e.axis_value)>.34):
		active=true
		device=e.device
	elif e is InputEventKey or e is InputEventMouseButton or (e is InputEventMouseMotion and e.relative.length()>1):
		active=false

func right():
	return Vector2(Input.get_joy_axis(device,JOY_AXIS_RIGHT_X),Input.get_joy_axis(device,JOY_AXIS_RIGHT_Y))

func rumble(level):
	if active and level>0 and Input.get_connected_joypads().has(device):
		Input.start_joy_vibration(device,.28*level,.15*level,.1)
