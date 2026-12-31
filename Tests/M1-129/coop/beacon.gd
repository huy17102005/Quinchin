extends SceneTree

const Discovery = preload("res://features/M1-129/coop/Discovery.gd")

func _initialize():
	run.call_deferred()

func run():
	var a = Discovery.new()
	var b = Discovery.new()
	var port = int(OS.get_cmdline_user_args()[0])
	assert(a.open(true,true,port,true)==OK)
	assert(b.open(true,true,port,false)==OK)
	b.announce(1)
	b.announce(1)
	await create_timer(0.2).timeout
	assert(a.poll(1).size()==1 and a.poll(4000).is_empty())
	a.close()
	b.close()
	print("PASS beacon")
	quit()
