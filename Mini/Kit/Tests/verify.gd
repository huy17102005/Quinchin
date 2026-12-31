extends SceneTree
const DEMO = preload("res://Demo.tscn")
const SCENES = [preload("res://MiniCapy/CapyC2.tscn"), preload("res://MiniCapy/CapyMocKhoa.tscn")]
const V = [Vector2.DOWN, Vector2(1,1), Vector2.RIGHT, Vector2(1,-1), Vector2.UP, Vector2(-1,-1), Vector2.LEFT, Vector2(-1,1)]
const ROW = ["s","se","e","ne","n","nw","w","sw"]
var loops := {}
var seen := {}

func _initialize():
	verify.call_deferred()

func verify():
	var count := 0
	for num in 2:
		var a = SCENES[num].instantiate()
		root.add_child(a)
		var lib = a.sprite.sprite_frames
		assert(a.member==[12,10][num] and not a.airborne())
		assert(a.scale==Vector2(0.5,0.5) and a.hat.position==Vector2(0,-76))
		assert(a.sprite.position==Vector2(-48,-98) and not a.sprite.centered)
		assert(lib.get_animation_names().size()==24)
		for kind in ["idle","walk","run"]:
			var cols = 1 if kind=="idle" else 12
			var path = "res://MiniCapy/"+str(a.name)+"/"+kind+".png"
			var img = load(path).get_image()
			assert(img and img.get_size()==Vector2i(96*cols,896))
			for i in 8:
				var key = kind+"_"+ROW[i]
				assert(lib.has_animation(key) and lib.get_frame_count(key)==cols and lib.get_animation_loop(key))
				assert(lib.get_animation_speed(key)=={"idle":1,"walk":12,"run":20}[kind])
				var hashes = {}
				for j in cols:
					var tex = lib.get_frame_texture(key,j)
					assert(tex.atlas.resource_path==path and tex.region==Rect2(j*96,i*112,96,112))
					var tile = img.get_region(Rect2i(tex.region))
					var bounds = tile.get_used_rect()
					assert(bounds.position.x>0 and bounds.position.y>0 and bounds.end.x<96 and bounds.end.y<112)
					assert(bounds.size.x>=45 and bounds.size.y>=68)
					if kind=="idle" and i==0:
						assert(bounds.end.y==99 and bounds.size.x==64)
						var green = 0
						for y in range(64,86):
							for x in range(37,60):
								var c = tile.get_pixel(x,y)
								if c.g>c.r+0.05:
									green+=1
						assert((green>0)==(a.member==12))
					hashes[hash(tile.get_data())]=true
					count+=1
				assert(hashes.size()==cols)
				if kind=="idle":
					a.face(V[i])
				else:
					a.set_motion(V[i],kind=="run")
				assert(a.sprite.animation==StringName(key))
		for i in 8:
			for j in 8:
				a.drive(V[i].normalized()*14)
				assert(is_equal_approx(a.sprite.speed_scale,1.0))
				a.sprite.set_frame_and_progress(6,0.25)
				a.drive(Vector2.RIGHT*50,V[j])
				assert(a.sprite.animation==StringName("run_"+ROW[j]))
				assert(a.sprite.frame==6 and is_equal_approx(a.sprite.frame_progress,0.25))
				a.drive(Vector2.ZERO)
				assert(a.sprite.animation==StringName("idle_"+ROW[j]) and a.sprite.frame==0)
				assert(a.hat.position==Vector2(0,-76))
		assert(a.position==Vector2.ZERO)
		a.free()
	assert(count==400)
	print("PASS 48 clips, 400 regions, member IDs, silhouettes and C2 patch")
	print("PASS 128 facing changes with phase, grounded anchor, speed and stop")
	for scene in SCENES:
		for kind in ["walk","run"]:
			for i in 8:
				var inst = scene.instantiate()
				root.add_child(inst)
				var id = str(inst.member)+kind+ROW[i]
				seen[id]={0:true}
				loops[id]=0
				inst.sprite.animation_looped.connect(func():loops[id]+=1)
				inst.sprite.frame_changed.connect(func():seen[id][inst.sprite.frame]=true)
				inst.set_motion(V[i],kind=="run")
	for step in 90:
		await process_frame
	assert(loops.size()==32)
	for id in loops:
		assert(loops[id]>0 and seen[id].size()==12)
	for child in root.get_children():
		child.free()
	print("PASS 32 motion loops played all frames")
	var demo = DEMO.instantiate()
	root.add_child(demo)
	for i in 4:
		await process_frame
	Input.action_press("ui_left")
	for i in 6:
		await process_frame
	assert(demo.manual and demo.center.x<480 and demo.actors.size()==2)
	for a in demo.actors:
		assert(a.sprite.animation==&"walk_w")
	Input.action_release("ui_left")
	await process_frame
	await process_frame
	for a in demo.actors:
		assert(a.sprite.animation==&"idle_w")
	demo.free()
	print("PASS demo movement and stop")
	quit()
