extends RefCounted

const IDS := ["poppy","fern"]
const SCHEMA := 2
const PROTOCOL := 1
const GAME := "lab-1"
var data := {}
var clock: Callable
var speed := 1.0

func _init(seed_value := 129):
	data = {"schema":SCHEMA,"protocol":PROTOCOL,"world":"farm-%d"%seed_value,
		"seed":seed_value,"branch":"root","session":"solo","revision":0,
		"profiles":{},"fund":30,"stock":1,"chest":1,"orders":{},"records":{},
		"day":0,"elapsed":0.0,"scene":"","kiln":0,"shipment":0,"processed":0,
		"family":{"progress":0},"history":[],"tip":"initial-%d"%seed_value}
	for id in IDS:
		data.profiles[id] = {"id":id,"bag":{"seed":0,"ore":0},"settings":{"large":id=="fern"},
			"area":"farm","x":3,"y":4,"sleep":false,"active":true,"seq":0}

func snapshot() -> Dictionary:
	return data.duplicate(true)

static func number(v) -> bool:
	return v is int and v>=0 and v<=2147483647

static func valid(d) -> bool:
	if not d is Dictionary or d.get("schema") != SCHEMA or d.get("protocol") != PROTOCOL:
		return false
	for k in ["world","branch","session","tip"]:
		if not d.get(k) is String or d[k].is_empty():
			return false
	for k in ["day","fund","stock","chest","revision","kiln","shipment","processed","seed"]:
		if not number(d.get(k)):
			return false
	for k in ["orders","records","profiles","family"]:
		if not d.get(k) is Dictionary:
			return false
	if not number(d.family.get("progress")) or not d.get("history") is Array or not d.get("scene") is String:
		return false
	if not d.get("elapsed") is float or not is_finite(d.elapsed) or d.elapsed<0 or d.elapsed>=1800:
		return false
	if d.scene not in ["","story","reunion","festival","boss","wedding"]:
		return false
	if not d.history.all(func(v):return v is String):
		return false
	for key in d.orders:
		var order = d.orders[key]
		if not key is String or not order is Dictionary or order.get("actor") not in IDS:
			return false
		if order.get("op") not in ["buy","take"] or not number(order.get("seq")):
			return false
	if d.profiles.size()!=2:
		return false
	for id in IDS:
		var p = d.profiles.get(id)
		if not p is Dictionary or p.get("id")!=id or not p.get("area") in ["farm","village"]:
			return false
		if not p.get("bag") is Dictionary or not p.get("settings") is Dictionary:
			return false
		if not number(p.bag.get("seed")) or not number(p.bag.get("ore")) or not number(p.get("seq")):
			return false
		if not number(p.get("x")) or not number(p.get("y")) or p.x>17 or p.y>9:
			return false
		if not p.get("active") is bool or not p.get("sleep") is bool:
			return false
	return true

func command(id, kind, extra := {}) -> Dictionary:
	var seq = data.profiles[id].seq+1
	var c = {"actor":id,"id":"%s-%s-%d-%d-%s"%[data.session,id,seq,data.revision,kind],"seq":seq,
		"revision":data.revision,"session":data.session,"op":kind,"qty":1}
	c.merge(extra,true)
	return c

func apply(id, c) -> String:
	if not c is Dictionary or not id in IDS or c.get("actor")!=id:
		return "actor"
	var p = data.profiles[id]
	if not p.active or not c.get("id") is String or c.id.is_empty() or c.id.length()>160:
		return "identity"
	if data.orders.has(c.id):
		return "duplicate"
	if c.get("session")!=data.session or not number(c.get("revision")) or c.revision!=data.revision:
		return "stale"
	if not number(c.get("seq")) or c.seq!=p.seq+1 or not c.get("op") is String:
		return "sequence"
	if not number(c.get("qty")) or c.qty!=1 or (p.sleep and c.op!="wake") or data.scene!="":
		return "blocked"
	var next = snapshot()
	var error = edit(next,next.profiles[id],c)
	if error!="ok":
		return error
	next.profiles[id].seq += 1
	next.revision += 1
	if not valid(next):
		return "invalid"
	data = next
	return "ok"

func edit(d, p, c) -> String:
	if c.op=="move":
		var dx = c.get("dx",0)
		var dy = c.get("dy",0)
		if not dx is int or not dy is int or dx not in [-1,0,1] or dy not in [-1,0,1] or abs(dx)+abs(dy)!=1:
			return "step"
		p.x += dx
		p.y += dy
		if Vector2i(p.x,p.y) in rocks(p.area) or p.y in [0,9] or (p.area=="village" and p.y<4):
			return "collision"
		return "ok"
	return special(d,p,c)

func label() -> String:
	var d = data.day
	return "Ngày %d – Mùa %s – Năm %d"%[1+d%30,["Xuân","Hạ","Thu","Đông"][int(d/30)%4],1+int(d/120)]

func advance(seconds: float) -> int:
	if data.scene!="" or seconds<0 or not is_finite(seconds*speed) or speed<=0:
		return 0
	var total: float = data.elapsed + seconds*speed
	if total>1800.0*(2147483647-data.day):
		return 0
	var count := floori((total+0.0000001)/1800.0)
	if count and (not number(data.fund+data.shipment) or not number(data.processed+count) or not number(data.revision+1) or not number(data.profiles.poppy.bag.ore+data.kiln)):
		return 0
	data.elapsed = maxf(0,total-count*1800.0)
	if count:
		morning(data,count)
		data.revision += 1
	return count

func morning(d,count):
	d.day += count
	d.processed += count
	d.fund += d.shipment
	d.shipment = 0
	d.profiles.poppy.bag.ore += d.kiln
	d.kiln = 0
	for p in d.profiles.values():
		p.sleep = false

func special(d,p,c):
	if c.op=="side":
		d.family.progress += 1
		return "ok"
	if c.op=="gate":
		if p.y!=4 or p.x!=(17 if p.area=="farm" else 0):
			return "gate"
		p.x = 0 if p.area=="farm" else 17
		p.area = "village" if p.area=="farm" else "farm"
		return "ok"
	if c.op=="wake":
		p.sleep = false
		return "ok"
	if c.op=="sleep":
		if p.area!="farm" or p.y!=4 or p.x not in [3,4]:
			return "bed"
		p.sleep = true
		if d.profiles.values().all(func(other):return other.sleep or not other.active):
			d.elapsed = 0.0
			morning(d,1)
		return "ok"
	return trade(d,p,c)


func trade(d,p,c):
	var buying = c.op=="buy"
	if not buying and c.op!="take":
		return "unknown"
	var target := Vector2i(6,4) if buying else Vector2i(9,5)
	if p.area!="farm" or abs(p.x-target.x)+abs(p.y-target.y)>1:
		return "distance"
	if buying:
		if d.fund<30 or d.stock<1:
			return "unavailable"
		d.stock -= 1
		d.fund -= 30
		p.bag.seed += 1
	else:
		if d.chest<1:
			return "empty"
		d.chest -= 1
		p.bag.ore += 1
	d.orders[c.id] = {"actor":p.id,"op":c.op,"seq":c.seq}
	return "ok"

func rocks(area):
	if area=="village":
		return [Vector2i(1,6),Vector2i(8,8),Vector2i(13,7)]
	return [Vector2i(2,2),Vector2i(5,6),Vector2i(10,3),Vector2i(13,5),Vector2i(14,5)]

const BOTH := ["story","reunion","festival","boss","wedding"]
var before_scene := {}

func begin_scene(kind):
	if kind not in BOTH or data.scene!="" or not data.profiles.values().all(func(p): return p.active and not p.sleep):
		return false
	before_scene = snapshot()
	data.scene = kind
	data.revision += 1
	return true

func disconnect_player(id):
	if data.scene!="":
		if before_scene:
			data = before_scene.duplicate(true)
		data.scene = ""
		before_scene.clear()
	var p = data.profiles[id]
	p.active = false
	p.sleep = false
	p.area = "farm"
	p.x = 3 if id=="poppy" else 4
	p.y = 4
	data.revision += 1
	if data.profiles.values().any(func(v):return v.active) and data.profiles.values().all(func(v):return not v.active or v.sleep):
		morning(data,1)
		data.elapsed = 0.0
