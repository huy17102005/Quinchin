extends SceneTree
const ACTOR = preload("res://GauChuoi/GauChuoi.tscn")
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
	assert(a.member==2 and a.airborne() and a.sprite.position==Vector2(-48,-116))
	var lib=a.sprite.sprite_frames
	assert(lib.get_animation_names().size()==24)
	var count:=0
	for mode in ["idle","walk","run"]:
		var path="res://GauChuoi/"+mode+".png"
		var img=load(path).get_image()
		assert(img.get_size()==Vector2i(1152,1024))
		for i in 8:
			var key=mode+"_"+DIR[i]
			assert(lib.has_animation(key) and lib.get_frame_count(key)==12 and lib.get_animation_loop(key))
			assert(lib.get_animation_speed(key)=={"idle":6,"walk":12,"run":18}[mode])
			var hashes={}
			for j in 12:
				var tex=lib.get_frame_texture(key,j)
				assert(tex.atlas.resource_path==path and tex.region==Rect2(j*96,i*128,96,128))
				var tile=img.get_region(Rect2i(tex.region))
				var b=tile.get_used_rect()
				assert(b.position.x>0 and b.end.x<96 and b.position.y>0)
				assert(b.size.y==95 and b.end.y<=112 and b.end.y>=106)
				if i==0 and mode=="idle" and j==0:
					assert(b.size.x==51 and b.end.y==109)
				for row in 3:
					var prev:=-1
					var width:=0
					for x in range(b.position.x,b.end.x):
						var pixel=tile.get_pixel(x,b.end.y-1-row)
						if pixel.a>0:
							assert(prev<0 or x==prev+1)
							assert((pixel.to_rgba32() >> 8) in [0x703d26,0xaa6034,0xd18b52])
							width+=1
							prev=x
					assert(width==3+2*row)
				var eye_count:=0
				for y in range(b.position.y+30,b.position.y+46):
					for x in range(b.position.x,b.end.x):
						if (tile.get_pixel(x,y).to_rgba32() >> 8)==0x321c18:
							eye_count+=1
				var num_eyes:int=[2,2,1,0,0,0,1,2][i]
				assert(eye_count==num_eyes*(3 if mode=="idle" and j==8 else 8))
				hashes[hash(tile.get_data())]=true
				count+=1
			assert(hashes.size()==12)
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
	print("PASS 288 frames, single brown tip, floating gap, blinks and 95 px height")
	for i in 8:
		for j in 8:
			a.drive(V[i].normalized()*32.0)
			assert(is_equal_approx(a.sprite.speed_scale,1.0))
			a.sprite.set_frame_and_progress(5,0.25)
			a.drive(Vector2.RIGHT*102,V[j])
			assert(a.sprite.frame==5 and a.sprite.animation==StringName("run_"+DIR[j]))
			assert(a.hat.position.y< -98 and a.position==Vector2.ZERO)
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
	assert(demo.actors[1].scale.is_equal_approx(Vector2(3.0,3.0)))
	assert(demo.manual and demo.pos.x>480 and demo.actors[1].sprite.animation==&"walk_e")
	Input.action_release("ui_right")
	await process_frame
	await process_frame
	assert(demo.actors[1].sprite.animation==&"idle_e")
	demo.free()
	print("PASS demo movement and stop")
	quit()
