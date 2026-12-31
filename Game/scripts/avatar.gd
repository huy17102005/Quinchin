extends RefCounted
# The portrait and walking body share the same palette and facial features.
const HAIR = ["412939","7a4028","b95833","c48a4c","394366","251f30"]
const SKIN = ["ffcf95","f8ae78","ce835e","99563f"]
const COAT = ["297779","c94845","8a5795","405c9a","ba7530"]
const EYE = ["392939","386571","476341","995329"]
const EDGE = Color("352637")

static func paint(n:CanvasItem,at:Vector2,unit:float,p:Array,side:Vector2,cycle:float,face_only=false,mood=0):
	# The foot point is the sprite pivot.
	var step=roundi(sin(cycle)*2.0)
	var turn=signi(roundi(side.x))
	var rear=side.y<-.45
	var hair=Color(HAIR[p[0]])
	var skin=Color(SKIN[p[1]])
	var suit=Color(COAT[p[2]])
	var eyes=Color(EYE[p[4]])
	var origin=at+Vector2(0,-1 if abs(step)==2 and not face_only else 0)
	var r=func(x,y,w,h,c):
		n.draw_rect(Rect2(origin+Vector2(x,y)*unit,Vector2(w,h)*unit),c)
	if not face_only:
		for s in [-1,1]:
			var lift=maxi(0,s*step)
			r.call(3*s-3,-10,6,9-lift,EDGE)
			r.call(3*s-2,-9,4,5-lift,Color("425176"))
			r.call(3*s-3,-4-lift,6,3,Color("6c4036"))
			r.call(3*s-2,-4-lift,4,1,Color("c27947"))
			r.call(s*8-2,-19-lift,5,9,EDGE)
			r.call(s*8-1,-18-lift,3,5,suit.lightened(.18))
			r.call(s*8-1,-13-lift,3,3,skin)
		r.call(-8,-22,16,14,EDGE)
		r.call(-7,-21,14,12,suit)
		r.call(-6,-20,4,10,suit.lightened(.16))
		r.call(-7,-12,14,2,Color("754039"))
		r.call(1,-12,3,2,Color("ffd369"))
	else:
		r.call(-10,-21,20,7,EDGE)
		r.call(-9,-20,18,6,Color("39706c"))
	r.call(-7,-23,14,5,EDGE)
	r.call(-6,-22,12,4,Color("ffe59e"))
	r.call(-5,-21,12,2,Color("ef9840"))
	r.call(-10,-37,20,14,EDGE)
	r.call(-8,-39,16,18,EDGE)
	r.call(-6,-40,12,20,EDGE)
	r.call(-11,-34,22,8,EDGE)
	if p[3]==1:
		r.call(-11,-33,22,16,EDGE)
		r.call(-10,-31,20,13,hair)
	if p[3]==2:
		r.call(-5,-44,10,7,EDGE)
		r.call(-4,-43,8,5,hair)
		r.call(-5,-39,10,2,Color("e28b42"))
	r.call(-9,-36,18,11,hair)
	r.call(-7,-38,14,10,hair)
	r.call(-5,-39,10,5,hair)
	r.call(-10,-34,20,7,hair)
	if not rear:
		var dx=turn
		r.call(-8+dx,-32,16,9,skin)
		r.call(-6+dx,-23,12,2,skin)
		r.call(-9+dx,-28,18,3,skin)
		r.call(-8+dx,-32,16,2,skin.darkened(.11))
		for x in [-5,3]:
			if mood==1:
				r.call(x+dx*2,-28,3,1,eyes)
			else:
				r.call(x+dx*2,-29,2,4,eyes)
				r.call(x+dx*2,-29,1,1,Color.WHITE)
			r.call(x-1+dx*2,-25,3,1,Color("e8866b"))
		r.call(-1+dx*2,-23,2,1,Color("884237"))
		if mood==2: r.call(-1+dx*2,-24,2,2,EDGE)
		if mood==1: r.call(-2+dx*2,-24,4,1,EDGE)
		r.call(-9,-35,18,4,hair)
		r.call(-8,-32,3,5,hair)
		r.call(-6,-32,4,3 if p[3]!=1 else 1,hair)
		r.call(0,-32,3,2,hair)
		r.call(6,-32,3,4,hair)
	else:
		r.call(-8,-32,16,9,hair)
		r.call(-6,-25,12,4,hair)
	r.call(-7,-36,8,2,hair.lightened(.2))
	r.call(-8,-34,4,1,hair.lightened(.28))
	r.call(4,-35,2,2,hair.lightened(.16))
	if p[3]==1:
		r.call(6,-33,4,2,Color("f9ce53"))
		r.call(7,-34,2,4,Color("fff2be"))
