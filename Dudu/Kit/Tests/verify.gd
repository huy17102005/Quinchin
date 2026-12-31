extends SceneTree
const ACTOR = preload("res://Dudu/Dudu.tscn")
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
	assert(a.member==7 and not a.airborne() and a.sprite.position==Vector2(-48,-100))
	var lib=a.sprite.sprite_frames
	assert(lib.get_animation_names().size()==24)
	var count:=0
	for mode in ["idle","walk","run"]:
		var path="res://Dudu/"+mode+".png"
		var img=load(path).get_image()
		assert(img.get_size()==Vector2i(1152,896))
		for i in 8:
			var key=mode+"_"+DIR[i]
			assert(lib.has_animation(key) and lib.get_frame_count(key)==12 and lib.get_animation_loop(key))
			assert(lib.get_animation_speed(key)=={"idle":6,"walk":12,"run":18}[mode])
			var hashes={}
			for j in 12:
				var tex=lib.get_frame_texture(key,j)
				assert(tex.atlas.resource_path==path and tex.region==Rect2(j*96,i*112,96,112))
				var tile=img.get_region(Rect2i(tex.region))
				var b=tile.get_used_rect()
				assert(b.position.x>0 and b.end.x<96 and b.position.y>0 and b.end.y<110 and b.size.y>=49)
				if i==0 and mode=="idle" and j==0:
					assert(b.size==Vector2i(41,56) and b.end.y==101)
				if i==0:
					# Both shoulders must join the chest without an internal outline.
					var phase=j*PI/6.0
					var cx=48+floori(0.5+sin(phase-0.45)*{"idle":0.85,"walk":1.4,"run":1.85}[mode])
					var cy=85+floori(0.5+{"idle":0.88*sin(phase),"walk":1.45*sin(2*phase),"run":-1.3+2.35*cos(2*phase-PI/3.0)}[mode])
					for sy in range(cy-4,cy-1):
						for sx in range(cx-13,cx+14):
							var pixel=tile.get_pixel(sx,sy)
							assert(pixel.a>0.9 and (pixel.to_rgba32() >> 8)!=0x305860)
					# Both palms keep a lit area even on the backswing.
					for side_sign in [-1,1]:
						var lit:=0
						for py in range(cy-3,cy+4):
							for distance in range(13,18):
								var color=tile.get_pixel(cx+distance*side_sign,py)
								if (color.to_rgba32() >> 8) in [0xa1d2ca,0xb9e1d9]:
									lit+=1
						assert(lit>=4)
				var eyes:=0
				var brows:=0
				var smile:=0
				var laugh:=0
				var brow_y:=0
				var eye_y:=112
				for y in range(b.position.y,b.end.y):
					for x in range(b.position.x,b.end.x):
						var c=tile.get_pixel(x,y)
						if c.a<0.9:
							continue
						var rgb=c.to_rgba32() >> 8
						if rgb==0x07517a:
							eyes+=1
							eye_y=mini(eye_y,y)
						if rgb in [0x5687ac,0x77a4bc]:
							brows+=1
							brow_y=maxi(brow_y,y)
						if rgb==0x124866:
							smile+=1
						if rgb==0x96c0da:
							laugh+=1
				if i in [3,4,5]:
					assert(eyes+brows+smile+laugh==0)
				else:
					var side=i in [2,6]
					assert(brows>= (4 if side else 12) and eyes>= (3 if side else 6))
					assert(eye_y>brow_y and smile>=3)
					assert((laugh>0)==(mode=="idle" and j in [4,5]))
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
	print("PASS 288 frames, brow dots, eyes, smile, laugh, back, shoulder continuity and size")
	for i in 8:
		for j in 8:
			a.drive(V[i].normalized()*32.0)
			assert(is_equal_approx(a.sprite.speed_scale,1.0))
			a.sprite.set_frame_and_progress(5,0.25)
			a.drive(Vector2.RIGHT*102,V[j])
			assert(a.sprite.frame==5 and a.sprite.animation==StringName("run_"+DIR[j]))
			assert(a.hat.position.y< -49 and a.position==Vector2.ZERO)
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
	assert(demo.actors[1].scale.is_equal_approx(Vector2(3.5,3.5)))
	assert(demo.manual and demo.pos.x>480 and demo.actors[1].sprite.animation==&"walk_e")
	Input.action_release("ui_right")
	await process_frame
	await process_frame
	assert(demo.actors[1].sprite.animation==&"idle_e")
	demo.free()
	print("PASS demo movement and stop")
	quit()
