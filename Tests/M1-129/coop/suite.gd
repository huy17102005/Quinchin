extends SceneTree
const State = preload("res://features/M1-129/coop/FarmState.gd")
const SCENE = preload("res://Farm.tscn")
func _initialize():
	run.call_deferred()

func run():
	var args = OS.get_cmdline_user_args()
	var count := 0
	for i in range(1,21):
		var name_id := "test%d"%i
		if (args.is_empty() or str(i) in args) and has_method(name_id):
			if await call(name_id) != true:
				quit(1)
				return
			print("PASS ",i)
			count += 1
	assert(count > 0)
	print("PASS suite ",count)
	quit()

func test1():
	var a = State.new()
	var b = State.new()
	var f = SCENE.instantiate()
	root.add_child(f)
	f.free()
	a.data.profiles.fern.bag.ore = 4
	assert(b.data.profiles.fern.bag.ore==0 and a.data.profiles.poppy.bag.ore==0)
	assert(a.data.profiles.poppy.settings != a.data.profiles.fern.settings)
	var copy = b.snapshot()
	copy.fund = 0
	assert(b.data.fund == 30)
	for id in ["first","second"]:
		assert(DirAccess.make_dir_recursive_absolute("user://coop-lab/"+id) == OK)
	return true

func test2():
	var a = State.new()
	var b = State.new()
	for dx in [1,-1,1]:
		var c = a.command("poppy","move",{"dx":dx})
		assert(a.apply("poppy",c)=="ok" and b.apply("poppy",c)=="ok")
	assert(a.snapshot()==b.snapshot())
	for v in [null,-2,"1",3.2,{},99999]:
		var bad = a.snapshot()
		bad.profiles.fern.x = v
		assert(not State.valid(bad))
		assert(a.apply("poppy",a.command("poppy","move",{"dx":v}))!="ok")
		assert(a.data==b.data)
	return true

func test3():
	var a = State.new()
	for fps in [30,60,144]:
		a = State.new()
		a.speed = 1800.0
		for i in fps:
			a.advance(1.0/fps)
		assert(a.data.day==1)
	a.advance(10)
	assert(a.label()=="Ngày 12 – Mùa Xuân – Năm 1")
	a.advance(19)
	assert("Hạ" in a.label())
	a.advance(90)
	assert(a.label()=="Ngày 1 – Mùa Xuân – Năm 2")
	return true

func test4():
	var a = State.new()
	a.data.day = 119
	a.data.elapsed = 1799.5
	for op in ["sleep","wake","sleep"]:
		assert(a.apply("fern",a.command("fern",op))=="ok")
	a.advance(0.1)
	assert(a.data.day==119 and a.data.elapsed>1799.5)
	assert(a.apply("poppy",a.command("poppy","sleep"))=="ok")
	assert(a.data.day==120 and a.data.processed==1)
	a.data.scene = "shared"
	a.advance(1800)
	assert(a.data.day==120)
	a.data.scene = ""
	a.advance(1800)
	assert(a.data.day==121)
	return true

func test5():
	var rng = RandomNumberGenerator.new()
	rng.seed = 129
	for i in 1000:
		var a = State.new()
		var buy = i%2==0
		for p in a.data.profiles.values():
			p.x = 6 if buy else 9
			p.y = 4 if buy else 5
		var op = "buy" if buy else "take"
		var queue = []
		for id in State.IDS:
			var c = a.command(id,op)
			for mutation in [{},{},{"qty":0},{"qty":2},{"actor":"other"},{"seq":4},{"revision":3}]:
				queue.append([id,c.merged(mutation,true)])
		while queue:
			var item = queue.pop_at(rng.randi_range(0,queue.size()-1))
			a.apply(item[0],item[1])
		assert(a.data.revision==1 and a.data.orders.size()==1)
		var key = "seed" if buy else "ore"
		assert(a.data.profiles.fern.bag[key]+a.data.profiles.poppy.bag[key]==1)
		assert(a.data.fund==(0 if buy else 30))
		var b = State.new()
		b.data = bytes_to_var(var_to_bytes(a.data))
		var receipt = b.data.orders.values()[0]
		assert(b.apply(receipt.actor,b.command(receipt.actor,op,{"id":b.data.orders.keys()[0]}))=="duplicate")
	var a = State.new()
	assert(a.apply("fern",a.command("fern","buy"))=="distance")
	a.data.profiles.fern.x=6
	a.data.fund=0
	assert(a.apply("fern",a.command("fern","buy"))=="unavailable")
	return true

func test6():
	var w = preload("res://features/M1-129/coop/Wire.gd").new()
	w.owner = "fern"
	var h = {"profile":"poppy","game":State.GAME,"protocol":1,"confirm":true}
	assert(w.admit(2,h.merged({"protocol":0},true))=="version")
	assert(w.admit(2,h.merged({"profile":"fern"},true))=="profile")
	assert(w.admit(2,h.merged({"confirm":false},true))=="consent")
	assert(w.admit(2,h)=="pending" and not w.remote)
	assert(w.admit(3,h)=="full")
	w.decide(false)
	assert(w.admit(3,h)=="pending")
	w.decide(true)
	assert(w.remote==3 and w.admit(4,h)=="full")
	w.close()
	var s = preload("res://features/M1-129/coop/CoopSession.gd").new()
	assert(s.join_room("fern",{})!=OK)
	s.free()
	return true

func test7():
	var d = preload("res://features/M1-129/coop/Discovery.gd").new()
	assert(d.open(false,false,32001,true)!=OK)
	var advert = {"room":"Quinchin Lab","seats":1,"version":State.GAME}
	for ip in ["127.0.0.1","127.0.0.1","invalid"]:
		d.observe(ip,advert,1000)
	assert(d.poll(4499).size()==1 and d.poll(4500).is_empty())
	d.close()
	assert(not d.socket)
	return true

func test8():
	var pair = linked()
	var host = pair[0]
	var guest = pair[1]
	var q = pair[2]
	host.approve(true)
	assert(host.submit(host.core.command("poppy","move",{"dx":1}))=="ok")
	deliver(pair,1)
	assert(guest.phase=="syncing" and guest.submit({})=="inactive")
	deliver(pair)
	assert(host.get_snapshot()==guest.get_snapshot() and guest.phase=="playing")
	for i in 2:
		host.submit(host.core.command("poppy","move",{"dx":1}))
	q.pop_front()
	deliver(pair)
	assert(host.get_snapshot()==guest.get_snapshot())
	assert(guest.submit(guest.core.command("fern","move",{"dx":1}))=="queued")
	deliver(pair)
	assert(host.get_snapshot()==guest.get_snapshot())
	host.free()
	guest.free()
	return true

const Session = preload("res://features/M1-129/coop/CoopSession.gd")

func linked(first="poppy", saved={}) -> Array:
	var h = Session.new()
	var g = Session.new()
	var q = []
	h.start_solo(first,{})
	h.set_phase("hosting")
	g.joining_copy = saved
	g.me = "fern" if first=="poppy" else "poppy"
	g.set_phase("joining")
	h.wire.transport = func(_id,m,_motion):q.append([g,1,m])
	g.wire.transport = func(_id,m,_motion):q.append([h,2,m])
	var pair = [h,g,q]
	g.connected(1)
	deliver(pair)
	return pair

func deliver(pair, limit=60):
	var q = pair[2]
	for i in limit:
		if q.is_empty():
			break
		var packet = q.pop_front()
		packet[0].receive(packet[1],packet[2])

func test9():
	var pair = linked()
	var h = pair[0]
	var g = pair[1]
	h.approve(true)
	deliver(pair)
	var original = g.get_snapshot()
	g.submit(g.core.command("fern","move",{"dx":1}))
	assert(g.smooth.fern.x==4 and g.core.data==original)
	deliver(pair)
	h.motion()
	h.motion()
	h.motion()
	var q = pair[2]
	q.reverse()
	q.pop_back()
	q.append(q[0])
	deliver(pair)
	assert(g.seen==3)
	g.smooth.poppy = Vector2(2,4)
	var x = g.position_of("poppy",0.02).x
	assert(x>2 and x<3 and h.core.data==g.core.data)
	h.free()
	g.free()
	return true

func test10():
	var a = State.new()
	a.data.profiles.poppy.x=9
	a.data.profiles.poppy.y=5
	assert(a.apply("poppy",a.command("poppy","take"))=="ok")
	a.data.profiles.poppy.x=17
	a.data.profiles.poppy.y=4
	assert(a.apply("poppy",a.command("poppy","gate"))=="ok")
	assert(a.data.profiles.fern.area=="farm" and a.data.profiles.poppy.area=="village")
	assert(a.apply("poppy",a.command("poppy","gate"))=="ok" and not a.data.chest)
	a.data.profiles.fern.x=10
	assert(a.apply("fern",a.command("fern","move",{"dy":-1}))=="collision")
	return true

func test11():
	var a = Session.new()
	a.use_slot("testone")
	a.start_solo("poppy",{})
	assert(not a.request_save("periodic"))
	assert(a.request_save("manual"))
	var b = Session.new()
	b.use_slot("testtwo")
	assert(b.storage.load_world().is_empty())
	b.use_slot("testone")
	assert(b.storage.load_world()==a.get_snapshot())
	a.free()
	b.free()
	return true

func test12():
	var db = Session.Saves.new("failures")
	var a = State.new()
	assert(db.save(a.data,"manual"))
	a.data.fund=9
	for step in ["no_space","permission","staged","verified","pointer"]:
		db.fail=step
		assert(not db.save(a.data,"manual"))
		assert(Session.Saves.new("failures").load_world().fund==30)
	db.fail=""
	assert(db.save(a.data,"exit"))
	var f = FileAccess.open(db.base+"worlds/"+db.fetch("worlds/current"),FileAccess.WRITE)
	f.store_buffer(var_to_bytes(a.snapshot()).slice(0,166))
	f.close()
	assert(db.load_world().fund==30)
	return true

func test13():
	var db = Session.Saves.new("rotate")
	var a = State.new()
	assert(db.pin("start",a.data))
	for i in 16:
		a.data.day=i
		assert(db.save(a.data,"manual"))
	assert(db.backups().size()==10 and db.fetch("milestones/start").day==0)
	assert(not db.pin("start",a.data))
	var old = a.snapshot()
	old.schema=1
	old.erase("history")
	assert(db.migrate(old).schema==2 and old.schema==1)
	old.schema=3
	assert(db.migrate(old).is_empty())
	assert(db.save(db.fetch("backups/"+db.backups()[1]),"choice"))
	assert(db.load_world().day==13)
	assert(db.promote("backups/gfuture",old))
	assert(db.promote("backups/gbroken",{"schema":1}))
	assert(db.save(a.data,"manual"))
	assert(db.fetch("backups/gfuture")==old)
	assert(db.restore_points(a.data.world,a.data.seed).size()==11)
	return restore_checks()

func restore_checks():
	var h = Session.new()
	h.use_slot("recovery")
	h.start_solo("poppy",{})
	var db = h.storage
	assert(h.request_save("manual"))
	assert(db.pin("good",h.get_snapshot()))
	assert(db.pin("elsewhere",State.new(733).snapshot()))
	assert(db.promote("milestones/broken",{"schema":1}))
	assert(h.submit(h.core.command("poppy","side"))=="ok")
	var before = h.get_snapshot()
	var disk = db.load_world()
	var points = h.restore_points()
	assert(points.size()==1 and points[0].name=="good")
	var pick = points[0]
	for phase in ["hosting","playing","syncing","waiting","idle"]:
		h.set_phase(phase)
		assert(h.restore_points().is_empty() and not h.restore_point(pick))
	h.set_phase("solo")
	var bad = pick.duplicate()
	bad.folder = "worlds"
	assert(not h.restore_point(bad))
	bad.folder = "milestones"
	bad.name = "../worlds/current"
	assert(not h.restore_point(bad))
	var foreign = db.restore_points("farm-733",733)[0]
	assert(not h.restore_point(foreign))
	assert(db.promote("milestones/good",before))
	assert(not h.restore_point(pick))
	assert(db.promote("milestones/good",disk))
	var newer = before.duplicate(true)
	newer.schema = 99
	assert(db.promote("worlds/gfuture",newer))
	assert(db.promote("worlds/previous","gfuture"))
	assert(h.restore_points().is_empty() and not h.restore_point(pick))
	assert(not h.request_save("manual") and db.error=="future")
	assert(db.fetch("worlds/gfuture")==newer)
	assert(db.promote("worlds/previous",db.fetch("worlds/current")))
	db.fail = "pointer"
	assert(not h.restore_point(pick))
	assert(db.load_world()==disk and h.get_snapshot()==before)
	db.fail = ""
	assert(h.restore_point(pick) and h.get_snapshot()==db.load_world())
	assert(h.core.data.family.progress==0)
	h.free()
	return true

func test14():
	var pair = linked()
	var h = pair[0]
	h.approve(true)
	deliver(pair)
	assert(h.core.begin_scene("boss"))
	h.core.data.fund=99
	h.lost(2)
	assert(h.core.data.fund==30 and h.core.data.scene=="" and h.phase=="hosting")
	for kind in State.BOTH:
		assert(not h.core.begin_scene(kind))
	assert(h.core.apply("fern",h.core.command("fern","move",{"dx":1}))=="identity")
	assert(h.submit(h.core.command("poppy","side"))=="ok")
	h.free()
	pair[1].free()
	return true

func test15():
	for id in State.IDS:
		for cut in range(5):
			var pair = linked(id)
			var h = pair[0]
			var g = pair[1]
			h.approve(true)
			deliver(pair)
			assert(h.request_handoff() and h.submit({})=="inactive")
			deliver(pair,cut)
			assert(not (h.authority and g.authority))
			if cut==4:
				assert(g.authority and h.phase=="idle" and g.phase=="solo")
			else:
				h.interrupted()
				g.interrupted()
				if h.authority and g.authority:
					assert(h.core.data.branch!=g.core.data.branch)
			h.free()
			g.free()
	return true

func test16():
	var pair = linked()
	var h = pair[0]
	var g = pair[1]
	h.approve(true)
	deliver(pair)
	var before = g.core.data.session
	g.submit(g.core.command("fern","side"))
	deliver(pair,1)
	g.lost(1)
	assert(g.authority and g.core.data.session!=before and g.core.data.family.progress==0)
	g.use_slot("fallback")
	assert(g.request_save("manual"))
	g.confirmed.clear()
	g.core.data.fund=0
	assert(g.recover() and g.core.data.fund==30)
	h.free()
	g.free()
	return true

func test17():
	for saved in [State.new(999).snapshot(), {"schema":-1}]:
		var pair = linked("poppy",saved)
		var h = pair[0]
		var g = pair[1]
		var before = h.get_snapshot()
		var notices = []
		g.recovery_notice.connect(func(msg):notices.append(msg))
		h.approve(true)
		deliver(pair)
		assert(g.phase=="idle" and notices==["unrelated"])
		assert(h.phase=="hosting" and h.wire.remote==0 and h.wire.pending.is_empty())
		assert(h.get_snapshot()==before and h.candidates.is_empty())
		h.free()
		g.free()
	for index in [0,1]:
		var a = Session.new()
		var b = Session.new()
		a.start_solo("poppy",{})
		a.use_slot("branch%d"%index)
		a.checkpoint()
		b.start_solo("fern",a.get_snapshot())
		assert(a.compare(b.core.data)=="same")
		b.core.data.branch="B"
		b.submit(b.core.command("fern","side"))
		b.checkpoint()
		assert(a.compare(b.core.data)=="incoming")
		a.core.data.branch="A"
		a.submit(a.core.command("poppy","move",{"dx":1}))
		a.checkpoint()
		assert(a.offer_choice(b.core.data)=="fork")
		assert(a.choose(index) and a.core.data.family.progress==index)
		var pins = DirAccess.get_files_at(a.storage.base+"milestones")
		assert(a.storage.fetch("milestones/"+pins[0]).family.progress==1-index)
		a.free()
		b.free()
	return true

func test18():
	var a = State.new()
	a.data.kiln=1
	a.data.shipment=7
	a.advance(3600)
	assert(a.data.fund==37 and a.data.profiles.poppy.bag.ore==1 and a.data.processed==2)
	return true

func test19():
	var a = State.new()
	var b = State.new()
	var started = Time.get_ticks_msec()
	for i in 10000:
		var c = a.command("poppy","move",{"dx":1 if i%2==0 else -1})
		assert(a.apply("poppy",c)=="ok")
		assert(b.apply("poppy",c)=="ok")
		assert(a.apply("poppy",c)!="ok")
	assert(a.data==b.data and a.data.revision==10000)
	print("seed=129 commands=10000 diff=0 ms=",Time.get_ticks_msec()-started)
	var count = get_node_count()
	var h = Session.new()
	var g = Session.new()
	root.add_child(h)
	root.add_child(g)
	var q = []
	var pair = [h,g,q]
	for i in 100:
		assert(h.start_solo("poppy",{})==OK)
		h.set_phase("hosting")
		g.me="fern"
		g.set_phase("joining")
		h.wire.transport = func(_id,m,_motion):q.append([g,1,m])
		g.wire.transport = func(_id,m,_motion):q.append([h,2,m])
		g.connected(1)
		deliver(pair)
		h.approve(true)
		deliver(pair)
		assert(g.phase=="playing" and h.get_snapshot()==g.get_snapshot())
		g.leave()
		h.lost(2)
		h.leave()
		assert(h.wire.peer==null and g.wire.peer==null and not h.discovery.socket)
		assert(get_node_count()==count+2 and h.wire.received.get_connections().size()==1)
	h.free()
	g.free()
	assert(get_node_count()==count)
	print("100 in-memory reconnects nodes before/after=",count,"/",get_node_count()," sockets created=0")
	return true

func test20():
	for file in ["CoopSession.gd","FarmState.gd","Saves.gd","Discovery.gd","Wire.gd"]:
		assert(file in DirAccess.get_files_at("res://features/M1-129/coop"))
	var h = Session.new()
	h.start_solo("poppy",{})
	h.use_slot("last")
	h.core.clock=func():return 0.75
	h._process(0.0)
	assert(h.core.data.elapsed==0.75)
	var saved = h.get_snapshot()
	h.storage.fail="no_space"
	assert(not h.request_save("manual") and h.get_snapshot()==saved)
	h.storage.fail=""
	assert(h.graceful_exit())
	var future = saved.duplicate(true)
	future.schema=99
	assert(h.storage.promote("worlds/gfuture",future))
	assert(h.storage.promote("worlds/current","gfuture"))
	assert(h.storage.load_world().is_empty() and h.storage.error=="future")
	assert(not h.storage.save(saved,"exit"))
	assert(h.storage.fetch("worlds/current")=="gfuture")
	h.free()
	return true
