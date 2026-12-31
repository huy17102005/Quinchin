extends Node

signal phase_changed(phase: String)
signal snapshot_ready(snapshot: Dictionary)
signal command_result(id: String, result: String)
signal branch_choice_required(choices: Array)
signal recovery_notice(message: String)
signal pairing_requested(profile: String)

const State = preload("FarmState.gd")
const Wire = preload("Wire.gd")
var core = State.new()
var wire = Wire.new()
var phase := "idle"
var me := ""
var authority := false
var automatic := true
var confirmed := {}
var generation := 0

func _init():
	wire.received.connect(receive)
	wire.connected.connect(connected)
	wire.dropped.connect(lost)

func set_phase(value: String):
	phase = value
	phase_changed.emit(value)

func get_snapshot() -> Dictionary:
	return core.snapshot()

func start_solo(profile: String, world: Dictionary) -> int:
	if phase!="idle" or profile not in State.IDS or (world.size() and not State.valid(world)):
		return ERR_INVALID_PARAMETER
	core = State.new()
	if world.size():
		core.data = world.duplicate(true)
	me = profile
	authority = true
	wire.owner = me
	generation += 1
	core.data.session = "%s-%d-%d-%d"%[me,OS.get_process_id(),Time.get_ticks_usec(),generation]
	for id in State.IDS:
		core.data.profiles[id].active = id==me
	set_phase("solo")
	return OK

func host_room(profile: String, world: Dictionary, options: Dictionary) -> int:
	var err := start_solo(profile,world)
	if err!=OK:
		return err
	err = wire.start(true,options)
	if err!=OK:
		leave()
		return err
	set_phase("hosting")
	return OK

func join_room(profile: String, endpoint: Dictionary) -> int:
	if phase!="idle" or profile not in State.IDS or endpoint.get("confirm")!=true:
		return ERR_INVALID_PARAMETER
	me = profile
	authority = false
	set_phase("joining")
	var err: int = wire.start(false,endpoint)
	if err!=OK:
		leave()
	return err

func connected(id):
	if not authority and id==1:
		wire.send(1,{"type":"hello","profile":me,"game":State.GAME,"protocol":State.PROTOCOL,"confirm":true,"copy":joining_copy})

func receive(sender: int, m: Dictionary):
	if authority and m.type=="hello" and phase in ["hosting","playing","syncing"]:
		var answer = wire.admit(sender,m)
		if answer=="pending":
			wire.pending["copy"] = m.get("copy",{})
			pairing_requested.emit(m.profile)
		else:
			wire.send(sender,{"type":"deny","reason":answer})
	elif not authority and sender==1 and m.type=="deny":
		recovery_notice.emit(str(m.reason))
		leave()
	else:
		handle(sender,m)

func approve(yes: bool):
	if wire.pending.is_empty():
		return
	if not yes:
		deny_pair("declined")
		return
	var alt = wire.pending.get("copy",{})
	# Never start syncing over an incompatible save, even after consent.
	if not alt is Dictionary or (not alt.is_empty() and compare(alt)=="unrelated"):
		deny_pair("unrelated")
		return
	if not alt.is_empty():
		checkpoint()
		if offer_choice(alt) in ["incoming","local","fork"]:
			return
	finish_pair()

func deny_pair(reason: String):
	candidates.clear()
	summaries.clear()
	var id = wire.decide(false)
	wire.send(id,{"type":"deny","reason":reason})

func leave():
	discovery.close()
	advertised = false
	candidates.clear()
	summaries.clear()
	joining_copy = {}
	timeout = 0.0
	transfer = ""
	barrier = -1
	backlog.clear()
	targets.clear()
	smooth.clear()
	seen = -1
	wire.close()
	authority = false
	confirmed.clear()
	set_phase("idle")

func _exit_tree():
	leave()

func _process(_dt):
	wire.pump()
	if phase=="joining" and wire.peer and wire.peer.get_connection_status()==MultiplayerPeer.CONNECTION_DISCONNECTED:
		recovery_notice.emit("Không kết nối được phòng.")
		leave()
	if advertised:
		advert_delay -= _dt
		if advert_delay<=0:
			discovery.announce(0 if wire.remote else 1)
			advert_delay = 1.0
	if timeout>0:
		timeout -= _dt
		if timeout<=0:
			interrupted()
	if candidates.is_empty() and authority and automatic and phase in ["solo","hosting","playing"]:
		var elapsed = core.clock.call() if core.clock.is_valid() else _dt
		if core.advance(elapsed):
			publish()
		accumulator += _dt
		if accumulator>=0.1:
			accumulator = 0.0
			motion()

func lost(id):
	if phase in ["offering","waiting","released"] and (id==1 or id==wire.remote):
		interrupted()
		return
	if not authority and id==1 and phase in ["playing","syncing"]:
		recover()
		return
	if authority and wire.remote==id:
		core.disconnect_player(wire.guest)
		wire.remote = 0
		wire.guest = ""
		barrier = -1
		backlog.clear()
		set_phase("hosting")
	if wire.pending.get("sender")==id:
		wire.pending.clear()
		candidates.clear()
		summaries.clear()


var barrier := -1
var backlog := []
var accumulator := 0.0


func publish():
	var state = get_snapshot()
	snapshot_ready.emit(state.duplicate(true))
	if wire.remote:
		if barrier>=0:
			backlog.append(state)
		else:
			wire.send(wire.remote,{"type":"state","value":state})

func submit(command: Dictionary) -> String:
	if not candidates.is_empty() or phase not in ["playing","hosting","solo","syncing"] or (not authority and phase!="playing"):
		return "inactive"
	if not authority:
		predict(command)
		wire.send(1,{"type":"cmd","value":command})
		return "queued"
	return execute(me,command)

func execute(actor, c) -> String:
	var result = core.apply(actor,c)
	if result=="ok":
		if c.op=="sleep" and storage:
			request_save("sleep")
		publish()
	var id = str(c.get("id",""))
	if actor==me:
		command_result.emit(id,result)
	else:
		wire.send(wire.remote,{"type":"result","id":id,"result":result})
	return result

func handle(sender,m):
	if m.type in ["offer","accept","release","taken"]:
		transfer_message(sender,m)
		return
	if phase in ["offering","released","waiting","idle"]:
		return
	if authority:
		if not wire.remote or sender!=wire.remote:
			return
		match m.type:
			"ack":
				if barrier<0 or m.get("revision")!=barrier or m.get("session")!=core.data.session:
					return
				barrier = -1
				for state in backlog:
					wire.send(sender,{"type":"state","value":state})
				backlog.clear()
				set_phase("playing")
				wire.send(sender,{"type":"ready","revision":core.data.revision})
			"resync":
				sync()
			"cmd":
				if phase=="playing" and m.get("value") is Dictionary:
					execute(wire.guest,m.value)
			_:
				extra(sender,m)
	elif sender==1:
		match m.type:
			"base","state":
				if not State.valid(m.get("value")):
					return
				var d = m.value
				if m.type=="state":
					if d.session!=core.data.session or d.revision<=core.data.revision:
						return
					if d.revision!=core.data.revision+1:
						set_phase("syncing")
						wire.send(1,{"type":"resync"})
						return
				targets.clear()
				core.data = d.duplicate(true)
				confirmed = get_snapshot()
				snapshot_ready.emit(get_snapshot())
				if m.type=="base":
					set_phase("syncing")
					wire.send(1,{"type":"ack","revision":d.revision,"session":d.session})
			"ready":
				if m.get("revision")==core.data.revision:
					set_phase("playing")
			"result":
				command_result.emit(str(m.get("id","")),str(m.get("result","")))
			_:
				extra(sender,m)

func extra(sender,m):
	if m.type=="motion":
		accept_motion(sender,m)

func sync():
	set_phase("syncing")
	checkpoint()
	barrier = core.data.revision
	backlog.clear()
	wire.send(wire.remote,{"type":"base","value":get_snapshot()})

var targets := {}
var smooth := {}
var serial := 0
var seen := -1

func motion():
	serial += 1
	var points := {}
	for id in State.IDS:
		var p = core.data.profiles[id]
		points[id] = Vector2(p.x,p.y)
	if wire.remote:
		wire.send(wire.remote,{"type":"motion","session":core.data.session,
			"rev":core.data.revision,"seq":serial,"points":points,"elapsed":core.data.elapsed},true)

func accept_motion(sender,m):
	if authority or sender!=1 or m.get("session")!=core.data.session or not State.number(m.get("seq")) or m.seq<=seen:
		return
	if m.get("rev")!=core.data.revision or not m.get("points") is Dictionary:
		return
	for id in State.IDS:
		if not m.points.get(id) is Vector2 or not m.points[id].is_finite():
			return
	seen = m.seq
	targets = m.points.duplicate()
	if m.get("elapsed") is float and m.elapsed>=0 and m.elapsed<1800:
		core.data.elapsed = m.elapsed

func position_of(id,dt):
	var p = core.data.profiles[id]
	var actual = Vector2(p.x,p.y)
	var target = actual if authority else targets.get(id,actual)
	var prev = smooth.get(id,actual)
	smooth[id] = prev.lerp(target,1.0-exp(-16*dt)) if prev.distance_to(target)<3 else target
	return smooth[id]

func predict(c):
	if c.get("op")=="move":
		var trial = State.new()
		trial.data = get_snapshot()
		if trial.apply(me,c)=="ok":
			var p = trial.data.profiles[me]
			smooth[me] = Vector2(p.x,p.y)

const Saves = preload("Saves.gd")
var storage
func use_slot(slot: String):
	storage = Saves.new(slot)

func request_save(reason: String) -> bool:
	if not authority or storage==null or not reason in storage.allowed or phase not in ["solo","hosting","playing","syncing"]:
		return false
	var before = core.snapshot()
	checkpoint()
	if storage.save(core.snapshot(),reason):
		return true
	core.data = before
	recovery_notice.emit("Không lưu được. Vẫn giữ phiên đang chơi.")
	return false

var transfer := ""
var timeout := 0.0

func request_handoff() -> bool:
	if not authority or phase!="playing" or not wire.remote or core.data.scene!="":
		return false
	if storage and not request_save("handoff"):
		return false
	transfer = core.data.session+"-"+str(core.data.revision)
	timeout = 5.0
	set_phase("offering")
	wire.send(wire.remote,{"type":"offer","token":transfer,"value":get_snapshot()})
	return true

func transfer_message(sender,m):
	if not authority and sender==1 and m.type=="offer" and phase=="playing":
		if not m.get("token") is String or not State.valid(m.get("value")) or m.value.session!=core.data.session:
			return
		confirmed = m.value.duplicate(true)
		transfer = m.token
		timeout = 5.0
		set_phase("waiting")
		wire.send(1,{"type":"accept","token":transfer})
	elif transfer!="" and m.get("token")==transfer:
		if phase=="offering" and m.type=="accept" and sender==wire.remote:
			authority = false
			set_phase("released")
			wire.send(sender,{"type":"release","token":transfer})
		elif phase=="waiting" and m.type=="release" and sender==1:
			core.data = confirmed.duplicate(true)
			wire.send(1,{"type":"taken","token":transfer})
			promote_player(false)
		elif phase=="released" and m.type=="taken" and sender==wire.remote:
			leave()

func promote_player(fork: bool):
	var old = core.data.session
	core.disconnect_player("poppy" if me=="fern" else "fern")
	core.data.session = me+"-"+str(OS.get_process_id())+"-"+str(Time.get_ticks_usec())
	if fork:
		core.data.branch = old+"-fork-"+core.data.session
		recovery_notice.emit("Không rõ trạng thái máy kia. Tiếp tục trên nhánh riêng.")
	authority = true
	wire.owner = me
	wire.remote = 0
	transfer = ""
	timeout = 0.0
	set_phase("solo")
	if storage:
		request_save("handoff")

func interrupted():
	if phase=="released":
		recovery_notice.emit("Đã nhả quyền. Chưa nhận được xác nhận.")
		leave()
	elif phase in ["waiting","offering"]:
		if phase=="waiting":
			core.data = confirmed.duplicate(true)
		wire.close()
		promote_player(true)

func recover() -> bool:
	var value = confirmed.duplicate(true)
	var source = "RAM"
	if not State.valid(value):
		value = storage.load_world() if storage else {}
		source = "bản lưu"
	if not State.valid(value):
		recovery_notice.emit("Không có bản hợp lệ. Dừng để chọn bản lưu.")
		leave()
		return false
	core.data = value
	wire.close()
	promote_player(true)
	recovery_notice.emit("Khôi phục từ "+source+". Lệnh sau lần xác nhận có thể mất.")
	snapshot_ready.emit(get_snapshot())
	return true

var candidates := []
var summaries := []

func checkpoint():
	stamp_snapshot(core.data)

func stamp_snapshot(d: Dictionary):
	var stamp = d.duplicate(true)
	stamp.erase("history")
	stamp.erase("tip")
	var key = var_to_bytes(stamp).hex_encode().sha256_text()
	if d.tip!=key:
		d.history.append(d.tip)
		d.tip = key

func compare(other: Dictionary) -> String:
	var here = core.data
	if not State.valid(other) or here.world!=other.world or here.seed!=other.seed:
		return "unrelated"
	if here.tip==other.tip:
		return "same"
	if here.tip in other.history:
		return "incoming"
	if other.tip in here.history:
		return "local"
	for key in here.history:
		if key in other.history:
			return "fork"
	return "unrelated"

func offer_choice(other: Dictionary) -> String:
	var kind = compare(other)
	if kind in ["same","unrelated"]:
		return kind
	candidates = [get_snapshot(),other.duplicate(true)]
	summaries.clear()
	for d in candidates:
		summaries.append({"day":d.day+1,"hour":d.elapsed/75,"fund":d.fund,
			"progress":d.family.progress,"revision":d.revision,"latest":d.tip,"branch":d.branch})
	branch_choice_required.emit(summaries.duplicate(true))
	return kind

func choose(index: int) -> bool:
	if not authority or index not in [0,1] or candidates.size()!=2 or not storage:
		return false
	var key = "alternate_"+storage.unique()
	if not storage.pin(key,candidates[1-index]):
		return false
	var chosen = candidates[index].duplicate(true)
	chosen.session = core.data.session
	if not storage.save(chosen,"choice"):
		return false
	core.data = chosen
	candidates.clear()
	summaries.clear()
	recovery_notice.emit("Đã giữ bản kia tại milestones/"+key)
	return true

var discovery = preload("Discovery.gd").new()
var joining_copy := {}
var advertised := false
var advert_delay := 0.0

func approve_branch(index):
	if not wire.pending or not choose(index):
		return false
	core.data.profiles[me].active = true
	finish_pair()
	return true

func finish_pair():
	var id = wire.decide(true)
	if id:
		core.data.profiles[wire.guest].active = true
		sync()

func graceful_exit():
	if authority and phase=="playing":
		return request_handoff()
	if authority and storage and not request_save("exit"):
		return false
	leave()
	return true

func can_restore() -> bool:
	return authority and phase=="solo" and storage!=null and not storage.base.is_empty() \
		and core.data.scene=="" and candidates.is_empty()

func restore_points() -> Array:
	if not can_restore():
		return []
	return storage.restore_points(core.data.world,core.data.seed)

func restore_point(point: Dictionary) -> bool:
	if not can_restore() or storage.has_newer_slot():
		return false
	for key in ["folder","name","digest"]:
		if not point.get(key) is String:
			return false
	var target = storage.restore_source(point.folder,point.name,point.digest)
	if not target or target.world!=core.data.world or target.seed!=core.data.seed or target.scene!="":
		return false
	# Prepare both snapshots off-line. The session only switches after a durable save.
	var prior = get_snapshot()
	stamp_snapshot(prior)
	var key = "undo_"+storage.unique()
	if not storage.pin(key,prior):
		return false
	target.session = me+"-"+storage.unique()
	target.branch = "restore-"+target.session
	for id in State.IDS:
		target.profiles[id].active = id==me
	stamp_snapshot(target)
	if not storage.save(target,"choice"):
		recovery_notice.emit("Chưa thể khôi phục. Vẫn giữ phiên hiện tại.")
		return false
	core.data = target
	core.before_scene.clear()
	targets.clear()
	smooth.clear()
	confirmed.clear()
	snapshot_ready.emit(get_snapshot())
	recovery_notice.emit("Đã khôi phục và ghim tiến độ trước đó.")
	return true
