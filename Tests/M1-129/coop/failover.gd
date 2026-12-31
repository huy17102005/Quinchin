extends "pair.gd"

# Runner terminates only the host it started. Keep the normal protocol and
# stop inside the transport, after apply but before the guest sees a receipt.
var cut := ""
var slot := ""
var buyer := ""

func send(id, m, motion):
	if host and cut != "rejoin":
		var before_state = cut=="before" and m.type=="state"
		var before_receipt = cut=="after" and m.type=="result"
		if before_state or before_receipt:
			assert(s.core.data.fund==0 and s.core.data.profiles[buyer].bag.seed==1)
			put("stop_here",true)
			OS.delay_msec(30000)
			quit(1)
			return
	super.send(id,m,motion)

func assert_purchase(d):
	assert(d.fund==0 and d.stock==0 and d.orders.size()==1)
	assert(d.profiles[buyer].bag.seed==1)
	assert(d.profiles[other_id(buyer)].bag.seed==0)

func other_id(id):
	return "fern" if id=="poppy" else "poppy"

func run():
	var a = OS.get_cmdline_user_args()
	end = Time.get_ticks_msec()+18000
	role = a[0]
	host = role=="host"
	other = "guest" if host else "host"
	folder = "res://"+a[1]+"/"
	file_mode = true
	cut = a[2]
	buyer = a[3]
	slot = a[4]+"_"+role
	var profile = other_id(buyer) if host else buyer
	s.automatic = false
	s.use_slot(slot)
	s.wire.transport = send
	s.command_result.connect(func(id,result):got[id]=result)
	s.pairing_requested.connect(func(_id):s.approve(true))
	var saved = s.storage.load_world()
	if host:
		if cut!="rejoin":
			assert(saved.is_empty())
			saved = s.State.new().snapshot()
			saved.profiles[buyer].x=6
		else:
			assert(saved.fund==30 and saved.orders.is_empty())
		assert(s.start_solo(profile,saved)==OK)
		s.set_phase("hosting")
		if cut!="rejoin":
			assert(s.request_save("manual"))
		put("listening",true)
	else:
		await wait_file("listening")
		s.me = profile
		if cut=="rejoin":
			assert_purchase(saved)
			s.joining_copy = saved
		s.set_phase("joining")
		s.connected(1)
	while s.phase!="playing":
		await pump()
		if host and s.summaries.size()==2:
			assert(cut=="rejoin")
			assert(s.summaries[0].fund==30 and s.summaries[1].fund==0)
			assert(s.summaries[0].branch!=s.summaries[1].branch)
			assert(s.approve_branch(1))
			var names = DirAccess.get_files_at(s.storage.base+"milestones")
			assert(names.size()==1 and s.storage.fetch("milestones/"+names[0]).fund==30)
	await barrier(0)
	if cut=="rejoin":
		var settled = s.get_snapshot()
		assert_purchase(settled)
		assert_purchase(s.storage.load_world())
		assert(s.submit(s.core.command(profile,"buy",{"id":"one-seed"}))==("duplicate" if host else "queued"))
		if not host:
			while not got.has("one-seed"):
				await pump()
			assert(got["one-seed"]=="duplicate")
		await barrier(1)
		assert(s.get_snapshot()==settled)
		print("PASS rejoin ",role," buyer=",buyer," receipts=1 diff=0")
	elif host:
		while true:
			await pump()
	else:
		var buy = s.core.command(profile,"buy",{"id":"one-seed"})
		assert(s.submit(buy)=="queued")
		await wait_file("host_gone")
		# Consume any state already published before the simulated disconnect.
		await pump()
		assert(not got.has(buy.id))
		var before = s.get_snapshot()
		assert(before.revision==(0 if cut=="before" else 1))
		s.lost(1)
		assert(s.authority and s.phase=="solo" and s.core.data.session!=before.session)
		assert(s.core.data.branch!=before.branch)
		if cut=="before":
			assert(s.core.data.fund==30 and s.core.data.stock==1)
			assert(s.submit(buy)=="stale")
			assert(s.submit(s.core.command(profile,"buy",{"id":buy.id}))=="ok")
		assert(s.submit(buy)=="duplicate")
		assert_purchase(s.get_snapshot())
		assert(s.request_save("manual"))
		assert_purchase(s.storage.load_world())
		print("PASS failover ",cut," buyer=",buyer," receipts=1")
	s.leave()
	s.free()
	quit()
