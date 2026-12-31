extends Node2D

const Session = preload("res://features/M1-129/coop/CoopSession.gd")
var s = Session.new()
var note := ""
var cooldown := 0.0
var spectator := false
var serial := 0
var me := "poppy"
var pending_id := ""
var waiting_exit := false

func _ready():
	add_child(s)
	s.command_result.connect(result)
	s.pairing_requested.connect(func(_id): note = "Có khách • Y đồng ý / N từ chối")
	s.recovery_notice.connect(func(text):note = text)
	var a = OS.get_cmdline_user_args()
	var err := 0
	if a.size()>=2 and a[0]=="host":
		err = s.host_room(me,{},{"port":int(a[1])})
	elif a.size()>=2 and a[0]=="join":
		me = "fern"
		err = s.join_room(me,{"port":int(a[1]),"confirm":true})
	else:
		err = s.start_solo(me,{})
	setup_lan()
	if err:
		note = "Không mở được phòng (%d)"%err

func result(id,status):
	if id==pending_id:
		pending_id = ""
	note = "Đã thực hiện" if status=="ok" else "Chưa thể: "+status

func issue(op, args={}):
	if not pending_id.is_empty():
		return
	var c = s.core.command(me,op,args)
	pending_id = c.id
	if s.submit(c)!="queued":
		pending_id = ""

func _unhandled_key_input(event):
	if not event.pressed or event.echo:
		return
	if not points.is_empty():
		restore_key(event.keycode)
		return
	tools(event.keycode)
	match event.keycode:
		KEY_Y: s.approve(true)
		KEY_N: s.approve(false)
		KEY_V: spectator = not spectator
		KEY_E:
			var p = s.core.data.profiles[me]
			if p.sleep:
				issue("wake")
			elif p.x==17 or (p.x==0 and p.area=="village"):
				issue("gate")
			elif p.x<=4:
				issue("sleep")
			elif p.x<=7:
				issue("buy")
			else:
				issue("take")

func _process(dt):
	if get_tree().current_scene==self:
		get_tree().auto_accept_quit = false
	if s.discovery.socket and not s.advertised:
		rooms = s.discovery.poll(Time.get_ticks_msec())
		if rooms:
			note = "Phòng " + str(rooms.keys()) + " • Nhập IP rồi F7"
	cooldown -= dt
	var dir = Input.get_vector("ui_left","ui_right","ui_up","ui_down")
	if points.is_empty() and not address.has_focus() and cooldown<=0 and dir.length()>0.4 and s.phase in ["playing","hosting","solo"]:
		var horizontal = abs(dir.x)>abs(dir.y)
		issue("move",{"dx":int(sign(dir.x)) if horizontal else 0,"dy":0 if horizontal else int(sign(dir.y))})
		cooldown = 0.14
	for id in s.State.IDS:
		s.position_of(id,dt)
	queue_redraw()

func box(x,y,w,h,color):
	draw_rect(Rect2(int(x),int(y),w,h),Color(color))

func text(x,y,line,size=18):
	draw_string(ThemeDB.fallback_font,Vector2(x,y),line,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color("fff3cc"))

func tree(x,y):
	box(x+13,y+20,9,21,"75433a")
	box(x+4,y+7,30,23,"27594a")
	box(x+9,y,18,32,"397751")
	box(x,y+11,34,13,"438958")
	box(x+7,y+6,17,9,"8dc45d")
	box(x+13,y+2,10,6,"cdda73")

func _draw():
	var d = s.core.data
	var p = d.profiles[me]
	var camera = me
	if spectator and p.sleep:
		camera = "fern" if me=="poppy" else "poppy"
	var farm = d.profiles[camera].area=="farm"
	box(0,0,960,540,"342638")
	text(25,29,s.core.label()+"   %02d:%02d   •   "%[int(d.elapsed/75),int(d.elapsed/1.25)%60]+("Sân trại" if farm else "Làng")+"   •   "+s.phase)
	text(25,55,"Quỹ %d     Hạt %d     Quặng %d     %s"%[d.fund,p.bag.seed,p.bag.ore,note])
	box(0,72,960,386,"86b965" if farm else "a3bb75")
	box(0,228,960,50,"e4bc78")
	for i in 80:
		box(i*173%954,82+i*71%360,6,3,"d4d878")
	for i in 20:
		tree(i*48,68)
		tree(i*48,414)
	for cell in s.core.rocks("farm" if farm else "village"):
		tree(140+cell.x*38,78+cell.y*38)
	var gx = 784 if farm else 137
	box(gx,214,42,6,"884634")
	box(gx,215,5,46,"884634")
	box(gx+37,215,5,46,"884634")
	text(gx-5,208,"Làng" if farm else "Trại")
	if farm:
		for x in [252,290]:
			box(x,237,34,31,"653941")
			box(x+3,238,28,25,"eb7a66")
			box(x+5,239,24,9,"fff1b8")
		box(354,220,71,47,"995431")
		box(348,215,83,12,"db5951")
		for i in 4:
			box(350+i*20,215,10,12,"ffdc96")
		text(356,246,"Hạt 30")
		if d.chest:
			box(482,277,37,27,"86422d")
			box(481,281,39,6,"f7bf54")
			box(497,283,7,9,"ffe79f")
	else:
		for i in 3:
			var x = 205+190*i
			box(x,137,125,72,"ffe3ad")
			for j in 6:
				box(x+9*j-6,132-7*j,137-18*j,8,"b54d40")
			box(x+45,165,32,44,"6b4434")
	for id in s.State.IDS:
		var other = d.profiles[id]
		if not other.active or other.area!=d.profiles[camera].area:
			continue
		var v = Vector2(146,88)+s.smooth.get(id,Vector2(other.x,other.y))*38
		var x = v.x+(-5 if id=="poppy" else 6)
		box(x,v.y+9,22,20,"f08072" if id=="poppy" else "39788a")
		box(x+2,v.y,18,16,"ffe3ad")
		box(x-2,v.y-3,26,6,"75433a")
		for dx in [5,14]:
			box(x+dx,v.y+6,3,3,"442234")
		if other.sleep:
			text(x,v.y-7,"Zzz")
	text(22,487,"Mũi tên di chuyển • E tại giường, quầy, rương hoặc cổng • E thức dậy • V xem bạn khi ngủ")
	text(22,517,"F5 lưu • F6 mở • F7 vào • F8 tìm • F9 nạp • F10 khôi phục • H rời • Q việc phụ • Y/N ghép")
	comparison()
	if not points.is_empty():
		draw_recovery()

var address := LineEdit.new()
var rooms := {}
const PORT := 42129

func setup_lan():
	s.use_slot(me)
	address.position = Vector2(694,20)
	address.size = Vector2(246,38)
	address.placeholder_text = "IP nội bộ • F6 / F7"
	add_child(address)
	address.text_submitted.connect(func(_value):address.release_focus())
	s.branch_choice_required.connect(func(_choices):note = "Chọn 1 hoặc 2")
	s.phase_changed.connect(func(value):
		pending_id = ""
		if waiting_exit and value=="idle":
			get_tree().quit())

func lan(host):
	var ip = address.text.strip_edges()
	if not s.Wire.private_ip(ip) or s.phase not in ["idle","solo"]:
		note = "Cần IP nội bộ hợp lệ và phiên riêng"
		return
	var d = s.get_snapshot()
	s.leave()
	var opts = {"ip":ip,"port":PORT,"lan":true,"confirm":true}
	if host:
		if s.host_room(me,d,opts)==OK:
			s.advertised = s.discovery.open(true,false,PORT+1,false)==OK
			note = "Đang chờ khách"
		else:
			s.start_solo(me,d)
			note = "Không tạo được phòng"
	else:
		me = "fern" if me=="poppy" else me
		s.use_slot(me)
		s.joining_copy = s.storage.load_world()
		if s.join_room(me,opts)!=OK:
			note = "Không vào được phòng"

func tools(key):
	match key:
		KEY_F5:
			note = "Đã lưu" if s.request_save("manual") else "Chỉ chủ phòng lưu"
		KEY_F6: lan(true)
		KEY_F7: lan(false)
		KEY_F8:
			if s.phase=="solo":
				if s.discovery.open(true,false,PORT+1,true)==OK:
					note = "Tìm phòng • Nhập IP"
				else:
					note = "Không mở được UDP"
		KEY_F10:
			points = s.restore_points()
			cursor = 0
			armed = false
			if not s.can_restore():
				note = "Chỉ khôi phục khi chơi riêng ngoài cảnh chung."
			elif s.storage.has_newer_slot():
				note = "Bản lưu cần phiên bản game mới hơn."
			elif points.is_empty():
				note = "Chưa có mốc hoặc bản dự phòng hợp lệ."
			else:
				note = "Chọn bản để xem trước"
				address.release_focus()
				address.hide()
		KEY_F9:
			if s.phase in ["solo","idle"]:
				var d = s.storage.load_world()
				if d:
					s.leave()
					s.start_solo(me,d)
		KEY_H:
			if s.graceful_exit():
				note = "Đang rời phiên"
		KEY_1, KEY_2:
			s.approve_branch(key-KEY_1)
		KEY_Q: issue("side")

func comparison():
	if s.summaries.size()==2:
		box(55,166,850,165,"422b3d")
		text(76,195,"Hai lịch sử • Nhấn 1 hoặc 2 để giữ, bản kia sẽ được ghim")
		for i in 2:
			var v = s.summaries[i]
			text(76,238+42*i,"%d. Ngày %d · %02d giờ · Quỹ %d · Tiến độ %d · r%d · %s"%[i+1,v.day,int(v.hour),v.fund,v.progress,v.revision,v.latest.left(10)])

func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST and is_inside_tree() and get_tree().current_scene==self:
		waiting_exit = true
		if s.phase=="idle":
			get_tree().quit()
		elif not s.graceful_exit():
			waiting_exit = false
			note = "Chưa thoát được, kiểm tra lưu hoặc bàn giao."

var points := []
var cursor := 0
var armed := false

func restore_key(key):
	match key:
		KEY_ESCAPE, KEY_F10:
			note = "Đã hủy khôi phục"
		KEY_UP, KEY_DOWN:
			cursor = posmod(cursor+(1 if key==KEY_DOWN else -1),points.size())
			armed = false
			return
		KEY_ENTER, KEY_KP_ENTER:
			if not armed:
				armed = true
				return
			if not s.restore_point(points[cursor]):
				note = "Không thể khôi phục. Vẫn giữ phiên hiện tại."
			else:
				spectator = false
				pending_id = ""
				note = "Đã khôi phục • F10 để xem mốc hoàn tác"
		_:
			return
	points.clear()
	armed = false
	address.show()

func draw_recovery():
	box(110,107,740,315,"2c2031")
	box(113,110,734,309,"e3b66b")
	box(116,113,728,303,"422b3d")
	text(143,150,"Khôi phục tiến độ",25)
	text(673,148,"%d / %d"%[cursor+1,points.size()])
	var point = points[cursor]
	var kind = "Dự phòng"
	if point.folder=="milestones":
		kind = "Hoàn tác" if point.name.begins_with("undo_") else "Mốc ghim"
	text(144,187,"%s   •   Ngày %d   •   %02d:%02d   •   r%d"%[kind,point.day,int(point.minutes/60),point.minutes%60,point.revision])
	text(144,220,"Quỹ %d đồng     •     Tiến độ %d     •     Mã %s"%[point.fund,point.progress,point.digest.left(8)])
	box(144,243,665,2,"9a6c56")
	var d = s.core.data
	text(144,277,"Đang chơi     Ngày %d   •   Quỹ %d đồng   •   Tiến độ %d"%[d.day+1,d.fund,d.family.progress])
	text(144,311,"Tiến độ hiện tại sẽ được ghim để bạn có thể quay lại.")
	if armed:
		text(144,373,"Nhấn Enter lần nữa để khôi phục     •     Esc hủy",20)
	else:
		text(144,373,"↑ ↓ Chọn bản     •     Enter chọn     •     Esc hủy",20)
