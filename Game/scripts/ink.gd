extends Node2D
const FontVN=preload("res://fonts/BeVietnamPro-SemiBold.ttf")
const Avatar=preload("res://scripts/avatar.gd")
const EMBLEM=preload("res://art/emblem.png")
const INK=Color("412534")
const WOOD=Color("804334")
const PAPER=Color("ffedbd")
const LIGHT=Color("fff8dc")
const GOLD=Color("ffcc60")
const PINE=Color("204544")
const MINT=Color("aee898")
const SHADE=Color("26183379")
const GLYPH={
	"Q":["01110","11011","11011","11011","11011","11110","01111"],
	"U":["11011","11011","11011","11011","11011","11011","01110"],
	"I":["1111","0110","0110","0110","0110","0110","1111"],
	"N":["11001","11101","11101","11111","10111","10011","10011"],
	"C":["01111","11001","11000","11000","11000","11001","01111"],
	"H":["11011","11011","11011","11111","11011","11011","11011"]}
var ink_alpha=1.0
func box(x,y,w,h,c):
	draw_rect(Rect2(x,y,w,h),Color(c,c.a*ink_alpha))

func label(s,x,y,size=22,color=INK,align=0):
	var w=FontVN.get_string_size(str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	draw_string(FontVN,Vector2(round(x-w*align*.5),y),str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color(color,color.a*ink_alpha))

func cut(x,y,w,h,c,k=5):
	box(x+k,y,w-k*2,h,c)
	box(x,y+k,k,h-2*k,c)
	box(x+w-k,y+k,k,h-2*k,c)

func panel(x,y,w,h,col=PAPER,stitch=false):
	cut(x+2,y+6,w,h,SHADE,8)
	cut(x,y,w,h,INK,8)
	cut(x+3,y+3,w-6,h-6,WOOD,6)
	cut(x+6,y+5,w-12,h-12,GOLD,5)
	cut(x+8,y+8,w-16,h-18,col,4)
	if stitch:
		for dx in range(17,w-21,13):
			for dy in [14,h-18]: box(x+dx,y+dy,7,2,Color("dca668"))
		for dy in range(22,h-24,13):
			for dx in [14,w-16]: box(x+dx,y+dy,2,7,Color("dca668"))

func chip(s,x,y,w,c=PINE,size=19):
	cut(x,y,w,40,Color("251a2b98"))
	cut(x,y,w,36,c)
	label(s,x+w*.5,y+25,size,LIGHT,1)

func logo(x,y):
	var u=9
	for layer in [0,1,2,3]:
		var xx=x
		for ch in "QUINCHIN":
			var g=GLYPH[ch]
			for j in 7:
				for i in g[j].length():
					if g[j][i]=="0": continue
					var a=xx+i*u
					var b=y+j*u
					match layer:
						0: box(a-7,b-7,u+14,u+23,INK)
						1: box(a-4,b-4,u+8,u+15,Color("aa5131"))
						2: box(a-2,b-2,u+4,u+6,Color("70332e"))
						3:
							box(a,b,u,u,[LIGHT,Color("fff4ad"),Color("ffe781"),GOLD,GOLD,Color("ffab43"),Color("f69039")][j])
							if j==0 or g[j-1][i]=="0": box(a,b,u,3,LIGHT)
			xx+=(g[0].length()+1)*u
	var cx=x+202
	cut(cx-122,y-55,244,49,INK)
	cut(cx-118,y-52,236,42,PINE)
	for side in [-1,1]:
		var sx=cx+side*93
		box(sx-4,y-35,9,9,GOLD)
		box(sx-1,y-39,3,17,LIGHT)
	label("Vùng đất",cx,y-21,29,LIGHT,1)
	for k in [-1,1]:
		var px=cx+k*150
		for t in 5:
			box(px+k*t*6-6,y-20-t*5,16,11,PINE)
			box(px+k*t*6-5,y-20-t*5,12,6,MINT)

func tool_icon(id,x,y):
	var stick=Color("cb7841")
	var iron=Color("aecdd0")
	if id==1:
		cut(x-12,y-8,24,22,INK,3)
		box(x-9,y-5,18,16,Color("4485a1"))
		box(x-9,y-5,18,5,Color("96e4de"))
		box(x-4,y-15,13,7,INK)
		box(x-1,y-12,7,4,GOLD)
		for i in 4:
			box(x+9+i*2,y-i*3,6,7,INK)
			box(x+10+i*2,y+1-i*3,4,4,iron)
		box(x+14,y-12,8,5,INK)
		return
	for layer in 2:
		for i in range(-6,6):
			var sword=id==4 and i>=-1
			var size=5 if sword else 3
			var c=iron if sword else stick
			if layer==0: size+=2
			box(x+i*2-size,y-i*2-size,2*size,2*size,INK if layer==0 else c)
		for i in range(-5,6):
			var px=x+i*2+8
			var py=y+i*2-8
			if id==2 and i<0: continue
			if id==0 and i<1: continue
			if id==4:
				px-=11
				py+=11
				if abs(i)>3: continue
			if id==3: py+=round(i*i*.26)
			var d=5 if id==2 or id==0 else 2
			if layer==0: d+=2
			box(px-d,py-d,2*d,2*d,INK if layer==0 else (GOLD if id==4 else iron))
	box(x+6,y-11,4,4,LIGHT)
