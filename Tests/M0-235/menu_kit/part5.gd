extends RefCounted

func run(t):
	var g = t.mount_scene("GraphicsPanel")
	assert(g.values.fps == 60 and g.values.quality == "high")
	assert(g.rows.get_node("on").disabled)
	var config := {"effects":[{"id":"water","label":"Gợn nước","levels":{"low":false}},{"id":"light","label":"Ánh sáng"}]}
	g.configure(config)
	var limits := []
	for i in 6:
		g.step("fps",1)
		limits.append(g.values.fps)
	assert(limits == [90,120,144,0,30,60])
	g.step("quality",1)
	g.step("quality",1)
	assert(g.values.quality == "low" and not g.effects.water)
	g.step("effect",1)
	g.step("on",1)
	assert(g.values.quality == "custom" and not g.effects.light)
	var calls := []
	g.preview_requested.connect(func(v): calls.append(v))
	g.apply_requested.connect(func(v): calls.append(v))
	g.cancelled.connect(func(): calls.append("cancel"))
	g.preview()
	g.apply()
	calls[0].enabled.light = true
	assert(not g.effects.light)
	g.step("on",1)
	g.cancel()
	assert(calls.size()==4 and not g.effects.light and calls.back()=="cancel")
	g.free()
	return true
