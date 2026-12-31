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

func sync():
	set_phase("syncing")

func handle(_sender,_m):
	pass
