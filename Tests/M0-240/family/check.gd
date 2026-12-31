extends SceneTree
const PLUSH = preload("res://features/M0-240/family/Plush.tscn")
func _initialize():
	call_deferred("test_all")
func test_all():
	var child = PLUSH.instantiate()
	root.add_child(child)
	child.set_process(false)
	var img: Image = child.SHEET.get_image()
	if img.get_size() != Vector2i(640,3328):
		quit(1)
		return
	for id in range(13):
		child.show_member(id)
		if child.airborne() != (id in [2,9]):
			quit(2)
			return
		var lo := 999
		var hi := -999
		for tick in range(180):
			child._process(1.0/60)
			lo = mini(lo,int(child.body.position.y))
			hi = maxi(hi,int(child.body.position.y))
		if child.airborne() and (hi-lo<3 or hi > -32):
			quit(3)
			return
		for d in range(4):
			child.drive([Vector2.DOWN,Vector2.RIGHT,Vector2.UP,Vector2.LEFT][d]*72)
			var seen = {}
			for tick in range(120):
				child._process(1.0/60)
				var idx: int = child.body.frame
				if idx/10 != id*4+d:
					quit(4)
					return
				seen[idx] = true
			if seen.size() != 8:
				quit(5)
				return
			child.drive(Vector2.ZERO)
			child._process(0.0)
			if child.body.frame % 10 > 1 or child.facing != d:
				quit(6)
				return
			for f in range(10):
				var rect := img.get_region(Rect2i(f*64,(id*4+d)*64,64,64)).get_used_rect()
				if not rect.has_area() or not Rect2i(1,1,62,62).encloses(rect):
					quit(7)
					return
	print("PASS 13 characters, 520 atlas cells, 4 directions, 8 movement phases, 2 airborne")
	child.queue_free()
	quit(0)
