extends SceneTree

const Session = preload("res://features/M1-129/coop/CoopSession.gd")
var s = Session.new()
var host := false
var file_mode := false
var folder := ""
var role := ""
var other := ""
var tx := 0
var rx := 0
var got := {}
var prefix := ""
var end := 0

func _initialize():
	run.call_deferred()

func put(name_id,value):
	var f = FileAccess.open(folder+name_id+".part",FileAccess.WRITE)
	f.store_var(value)
	f.close()
	assert(DirAccess.rename_absolute(folder+name_id+".part",folder+name_id)==OK)

func read(name_id):
	var f = FileAccess.open(folder+name_id,FileAccess.READ)
	return f.get_var()

func send(_id,m,_motion):
	tx += 1
	put(role+str(tx),m)

func pump():
	if Time.get_ticks_msec()>end:
		printerr("TIMEOUT ",role," ",s.phase," ",s.core.data.revision)
		quit(1)
	if file_mode:
		while FileAccess.file_exists(folder+other+str(rx+1)):
			rx += 1
			s.receive(2 if host else 1,read(other+str(rx)))
	else:
		s.wire.pump()
	await process_frame

func wait_file(key):
	while not FileAccess.file_exists(folder+key):
		await pump()

func barrier(index):
	var key = "_state"+str(index)
	put(role+key,s.get_snapshot())
	await wait_file(other+key)
	assert(s.get_snapshot()==read(other+key))
	put(role+key+"ok",true)
	await wait_file(other+key+"ok")

func run():
	end = Time.get_ticks_msec()+25000
	var a = OS.get_cmdline_user_args()
	role = a[0]
	host = role=="host"
	other = "guest" if host else "host"
	folder = "res://"+a[1]+"/"
	file_mode = a[2]=="files"
	var profile = a[3]
	var opts = {"port":int(a[4]),"confirm":true}
	s.automatic = false
	s.command_result.connect(func(id,result): got[id] = result)
	s.pairing_requested.connect(func(_id): s.approve(true))
	if role=="third":
		s.recovery_notice.connect(func(msg):got["denied"]=msg)
		assert(s.join_room(profile,opts)==OK)
		while not got.has("denied"):
			await pump()
		print("PASS third ",got.denied)
		put("third_done",true)
		s.free()
		quit()
		return
	if host:
		var state = s.State.new()
		for p in state.data.profiles.values():
			p.x=6
		state.data.shipment=7
		state.data.kiln=1
		if file_mode:
			s.start_solo(profile,state.data)
			s.wire.transport = send
			s.set_phase("hosting")
		else:
			assert(s.host_room(profile,state.data,opts)==OK)
		s.use_slot("paired")
		put("listening",true)
	else:
		await wait_file("listening")
		if file_mode:
			s.me = profile
			s.set_phase("joining")
			s.wire.transport = send
			s.connected(1)
		else:
			assert(s.join_room(profile,opts)==OK)
	while s.phase!="playing":
		await pump()
	await barrier(0)
	if not file_mode:
		put(role+"_joined",true)
		await wait_file("third_done")
	# Prepare both purchase attempts before either one reaches the host.
	var buy = s.core.command(profile,"buy")
	put(role+"_order",true)
	await wait_file(other+"_order")
	s.submit(buy)
	while not got.has(buy.id) or s.core.data.revision<1:
		await pump()
	await barrier(1)
	assert(s.core.data.stock==0 and s.core.data.fund==0)
	var ops := []
	for i in 11:
		ops.append(["host","move",{"dx":1}])
	ops.append(["host","gate",{}])
	for i in 2:
		ops.append(["guest","move",{"dx":-1}])
	ops.append(["guest","sleep",{}])
	ops.append(["host","gate",{}])
	for i in 13:
		ops.append(["host","move",{"dx":-1}])
	ops.append(["host","sleep",{}])
	var rev = 1
	for item in ops:
		rev+=1
		if role==item[0]:
			var c = s.core.command(profile,item[1],item[2])
			got.erase(c.id)
			s.submit(c)
			while not got.has(c.id):
				await pump()
			assert(got[c.id]=="ok")
		while s.core.data.revision<rev:
			await pump()
		await barrier(rev)
	assert(s.core.data.day==1 and s.core.data.fund==7 and s.core.data.kiln==0)
	if host:
		assert(s.request_save("manual"))
		var reloaded = s.storage.load_world()
		assert(reloaded==s.get_snapshot())
		assert(s.core.apply(profile,buy)=="duplicate" or s.core.data.stock==0)
	print("PASS pair ",role," revisions=",rev+1," diff=0")
	s.leave()
	s.free()
	quit()
