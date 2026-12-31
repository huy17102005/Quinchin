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
