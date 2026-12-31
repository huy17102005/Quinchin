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
		wire.send(1,{"type":"hello","profile":me,"game":State.GAME,"protocol":State.PROTOCOL,"confirm":true})

func receive(sender: int, m: Dictionary):
	if authority and m.type=="hello":
		var answer = wire.admit(sender,m)
		if answer=="pending":
			pairing_requested.emit(m.profile)
		else:
			wire.send(sender,{"type":"deny","reason":answer})
	elif not authority and sender==1 and m.type=="deny":
		recovery_notice.emit(str(m.reason))
		leave()
	else:
		handle(sender,m)

func approve(yes: bool):
	var id = wire.decide(yes)
	if id and yes:
		core.data.profiles[wire.guest].active = true
		sync()
	elif id:
		wire.send(id,{"type":"deny","reason":"declined"})

func leave():
	wire.close()
	authority = false
	confirmed.clear()
	set_phase("idle")

func _exit_tree():
	leave()

func _process(_dt):
	wire.pump()

func lost(id):
	if wire.pending.get("sender")==id:
		wire.pending.clear()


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
	if phase not in ["playing","hosting","solo","syncing"] or (not authority and phase!="playing"):
		return "inactive"
	if not authority:
		wire.send(1,{"type":"cmd","value":command})
		return "queued"
	return execute(me,command)

func execute(actor, c) -> String:
	var result = core.apply(actor,c)
	if result=="ok":
		publish()
	var id = str(c.get("id",""))
	if actor==me:
		command_result.emit(id,result)
	else:
		wire.send(wire.remote,{"type":"result","id":id,"result":result})
	return result

func handle(sender,m):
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

func extra(_sender,_m):
	pass

func sync():
	set_phase("syncing")
	barrier = core.data.revision
	backlog.clear()
	wire.send(wire.remote,{"type":"base","value":get_snapshot()})
