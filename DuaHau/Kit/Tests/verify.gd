extends SceneTree
const ACTOR = preload("res://DuaHau/DuaHau.tscn")
const DEMO = preload("res://Demo.tscn")
const V = [Vector2.DOWN,Vector2(1,1),Vector2.RIGHT,Vector2(1,-1),Vector2.UP,Vector2(-1,-1),Vector2.LEFT,Vector2(-1,1)]
const DIR = ["s","se","e","ne","n","nw","w","sw"]
var seen := {}
var loops := {}
func _initialize():
	verify.call_deferred()

func verify():
	var a=ACTOR.instantiate()
	root.add_child(a)
	assert(a.scale.is_equal_approx(Vector2(1.0,1.0)))
	assert(a.member==1 and not a.airborne() and a.sprite.position==Vector2(-64,-100))
	var lib=a.sprite.sprite_frames
	assert(lib.get_animation_names().size()==24)
	var count:=0
	for mode in ["idle","walk","run"]:
		var path="res://DuaHau/"+mode+".png"
		var img=load(path).get_image()
		assert(img.get_size()==Vector2i(1536,896))
		for i in 8:
			var key=mode+"_"+DIR[i]
			assert(lib.has_animation(key) and lib.get_frame_count(key)==12 and lib.get_animation_loop(key))
			assert(lib.get_animation_speed(key)=={"idle":6,"walk":12,"run":18}[mode])
			var hashes={}
			for j in 12:
				var tex=lib.get_frame_texture(key,j)
				assert(tex.atlas.resource_path==path and tex.region==Rect2(j*128,i*112,128,112))
				var tile=img.get_region(Rect2i(tex.region))
				var b=tile.get_used_rect()
				assert(b.position.x>0 and b.end.x<128 and b.position.y>0 and b.end.y<110 and b.size.y>=44)
				if i==0 and mode=="idle" and j==0:
					assert(b.size==Vector2i(101,51) and b.end.y==101)
				var details:=0
				var feet:=0
				var seeds:={}
				for y in range(b.position.y,b.end.y):
					for x in range(b.position.x,b.end.x):
						var c=tile.get_pixel(x,y)
						if c.a<0.9:
							continue
						if c.r8==52 and c.g8==29 and c.b8==36:
							details+=1
							if i==0 and mode=="idle" and j==0 and y>=70:
								seeds[int(x/16.0)]=true
						if y>=85 and c.r8==255 and c.g8==245 and c.b8==235:
							feet+=1
				assert(feet>5)
				if i==0 and mode=="idle" and j==0:
					assert(seeds.size()==4)
				if i in [0,1,7]:
					assert(details>=40)
				else:
					assert(details<6)
				hashes[hash(tile.get_data())]=true
				count+=1
			assert(hashes.size()>=(8 if mode=="idle" else 12))
			var actor=ACTOR.instantiate()
			root.add_child(actor)
			seen[key]={0:true}
			loops[key]=0
			actor.sprite.animation_looped.connect(func():loops[key]+=1)
			actor.sprite.frame_changed.connect(func():seen[key][actor.sprite.frame]=true)
			if mode=="idle":
				actor.face(V[i])
			else:
				actor.set_motion(V[i],mode=="run")
			assert(actor.sprite.animation==StringName(key))
	assert(count==288)
	print("PASS 288 frames, front detail, plain back, ivory feet and standing size")
	for i in 8:
		for j in 8:
			a.drive(V[i].normalized()*32.0)
			assert(is_equal_approx(a.sprite.speed_scale,1.0))
			a.sprite.set_frame_and_progress(5,0.25)
			a.drive(Vector2.RIGHT*102,V[j])
			assert(a.sprite.frame==5 and a.sprite.animation==StringName("run_"+DIR[j]))
			assert(a.hat.position.y< -40 and a.position==Vector2.ZERO)
			a.drive(Vector2.ZERO)
			assert(a.sprite.animation==StringName("idle_"+DIR[j]))
	print("PASS 64 direction changes, retained phase and stop")
	for step in 135:
		await process_frame
	for key in loops:
		assert(loops[key]>0 and seen[key].size()==12)
	for child in root.get_children():
		child.free()
	print("PASS 24 complete loops")
	var demo=DEMO.instantiate()
	root.add_child(demo)
	for i in 4:
		await process_frame
	Input.action_press("ui_right")
	for i in 6:
		await process_frame
	assert(demo.actors[1].scale.is_equal_approx(Vector2(2.5,2.5)))
	assert(demo.manual and demo.pos.x>480 and demo.actors[1].sprite.animation==&"walk_e")
	Input.action_release("ui_right")
	await process_frame
	await process_frame
	assert(demo.actors[1].sprite.animation==&"idle_e")
	demo.free()
	print("PASS demo movement and stop")
	quit()
