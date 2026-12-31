extends SceneTree
const ACTOR = preload("res://Capy/Capy.tscn")
const DEMO = preload("res://Demo.tscn")
const ROWS = ["s","se","e","ne","n","nw","w","sw"]
const V = [Vector2.DOWN,Vector2(1,1),Vector2.RIGHT,Vector2(1,-1),Vector2.UP,Vector2(-1,-1),Vector2.LEFT,Vector2(-1,1)]
var loops := {}
var seen := {}
func _initialize():
	verify.call_deferred()

func verify():
	var a = ACTOR.instantiate()
	root.add_child(a)
	var lib = a.sprite.sprite_frames
	assert(a.sprite.position==Vector2(-48,-100) and not a.sprite.centered)
	assert(lib.get_animation_names().size()==24)
	var count := 0
	for kind in ["idle","walk","run"]:
		var cols = 1 if kind=="idle" else 12
		var img = load("res://Capy/"+kind+".png").get_image()
		assert(img and img.get_size()==Vector2i(96*cols,112*8))
		for i in 8:
			var key = kind+"_"+ROWS[i]
			assert(lib.has_animation(key) and lib.get_frame_count(key)==cols)
			assert(lib.get_animation_loop(key))
			assert(lib.get_animation_speed(key)=={"idle":1,"walk":12,"run":20}[kind])
			var hashes = {}
			for j in cols:
				var tex = lib.get_frame_texture(key,j)
				assert(tex.atlas.resource_path=="res://Capy/"+kind+".png")
				assert(tex.region==Rect2(j*96,i*112,96,112))
				var tile = img.get_region(Rect2i(tex.region))
				var bounds = tile.get_used_rect()
				assert(bounds.position.x>0 and bounds.position.y>0 and bounds.end.x<96 and bounds.end.y<112)
				assert(bounds.size.x>=40 and bounds.size.y>=72)
				if kind=="idle" and i==0:
					assert(bounds.size.y==95 and bounds.end.y==101)
					assert(tile.get_pixel(48,93).a>0.9 and tile.get_pixel(48,94).a==0)
					for center in [36,60]:
						for y in range(91,98):
							for x in range(center-8,center+9):
								assert(tile.get_pixel(x,y).a>0.9)
						assert(tile.get_pixel(center,100).a==0)
						for x in [center-3,center+3]:
							assert(tile.get_pixel(x,100).a>0.9)
				var blue_count := 0
				for y in range(12, 53):
					for x in 96:
						var c = tile.get_pixel(x,y)
						if c.a>0.9 and c.b>c.r+0.2:
							blue_count+=1
				if i in [3,4,5]:
					assert(blue_count==0)
				else:
					assert(blue_count>70)
				hashes[hash(tile.get_data())] = true
				count+=1
			assert(hashes.size() == cols)
			if kind=="idle":
				a.face(V[i])
			else:
				a.set_motion(V[i],kind=="run")
			assert(a.sprite.animation==StringName(key))
	assert(count==200)
	print("PASS atlas: 24 clips, 200 regions, frame sizes, alpha margins, direction mapping and unique frames within clips")
	for i in 8:
		for j in 8:
			a.set_motion(V[i],false)
			a.sprite.set_frame_and_progress(6,0.25)
			a.set_motion(V[j],true)
			assert(a.sprite.frame==6 and is_equal_approx(a.sprite.frame_progress,0.25))
			assert(a.sprite.animation==StringName("run_"+ROWS[j]))
			a.set_velocity(Vector2.ZERO)
			assert(a.sprite.animation==StringName("idle_"+ROWS[j]))
			assert(a.sprite.frame==0)
	a.set_velocity(Vector2(60,0),true)
	assert(a.sprite.speed_scale==0.5)
	a.set_motion(Vector2(NAN,NAN))
	assert(a.sprite.animation==&"idle_e")
	a.drive(Vector2.ZERO, Vector2.UP)
	assert(a.sprite.animation==&"idle_n" and a.get_node("HatAnchor").position==Vector2(0,-94))
	a.drive(Vector2(120,0),Vector2(-1,1))
	assert(a.sprite.animation==&"run_sw")
	a.drive(Vector2(-32,0))
	assert(a.sprite.animation==&"walk_w")
	assert(a.position==Vector2.ZERO)
	print("PASS drop visibility, drive with optional look and stationary anchor")
	a.free()
	print("PASS 64 changes of direction and gait, retained phase, idle, input speed")
	for kind in ["walk","run"]:
		for i in 8:
			var actor = ACTOR.instantiate()
			root.add_child(actor)
			var id = kind+"_"+ROWS[i]
			seen[id] = {0:true}
			loops[id] = 0
			actor.sprite.animation_looped.connect(func():loops[id]+=1)
			actor.sprite.frame_changed.connect(func():seen[id][actor.sprite.frame]=true)
			actor.set_motion(V[i],kind=="run")
	for step in 90:
		await process_frame
	for id in loops:
		assert(loops[id]>0 and seen[id].size()==12)
	for child in root.get_children():
		child.free()
	print("PASS 16 animated instances, every walking/running frame played and looped")
	var demo = DEMO.instantiate()
	root.add_child(demo)
	assert(demo.actors.size()==8)
	for step in 4:
		await process_frame
	Input.action_press("ui_right")
	for step in 8:
		await process_frame
	Input.action_release("ui_right")
	assert(demo.free_play and demo.pos.x>480 and demo.player.sprite.animation==&"walk_e")
	await process_frame
	await process_frame
	assert(demo.player.sprite.animation==&"idle_e")
	demo.free()
	print("PASS demo movement and stop")
	quit()
