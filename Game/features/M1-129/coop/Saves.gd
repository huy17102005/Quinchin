extends RefCounted
const State = preload("FarmState.gd")
var base := ""
var fail := ""
var error := ""
var allowed := ["manual","sleep","exit","handoff","choice"]

func _init(slot: String):
	if slot.is_empty() or not slot.is_valid_identifier() or slot.length()>48:
		return
	base = "user://coop-lab/" + slot + "/"
	for folder in ["settings","profiles","worlds","backups","milestones"]:
		DirAccess.make_dir_recursive_absolute(base+folder)

func fetch(path):
	if not FileAccess.file_exists(base+path):
		return null
	var f = FileAccess.open(base+path,FileAccess.READ)
	if not f or f.get_length()<12 or f.get_length()>8388608:
		return null
	var bytes = f.get_buffer(f.get_length())
	f.close()
	var packet = bytes_to_var(bytes)
	if not packet is Array or packet.size()!=2 or not packet[0] is PackedByteArray:
		return null
	if packet[0].hex_encode().sha256_text()!=packet[1]:
		return null
	return bytes_to_var(packet[0])

func write(path, value):
	var buf = var_to_bytes(value)
	var f = FileAccess.open(base+path,FileAccess.WRITE)
	if not f:
		return false
	var ok = f.store_buffer(var_to_bytes([buf,buf.hex_encode().sha256_text()]))
	f.flush()
	f.close()
	return ok and fetch(path)==value


func unique() -> String:
	return "%d_%d_%d"%[int(Time.get_unix_time_from_system()*1000000),OS.get_process_id(),Time.get_ticks_usec()]

func replace(tmp,path):
	return DirAccess.rename_absolute(base+tmp,base+path)==OK

func promote(path,value):
	var tmp = path+".tmp"+unique()
	return write(tmp,value) and replace(tmp,path)

func load_world() -> Dictionary:
	for name in ["current","previous"]:
		var ref = fetch("worlds/"+name)
		if ref is String and ref.is_valid_identifier():
			var d = fetch("worlds/"+ref)
			if State.valid(d):
				return d
	return {}

func save(d,reason):
	error = ""
	if base.is_empty() or not reason in allowed or not State.valid(d):
		return false
	var id = "g"+unique()
	var path = "worlds/"+id
	var tmp = path+".tmp"
	if fail in ["no_space","permission"] or not write(tmp,d) or fail=="staged":
		return false
	if not State.valid(fetch(tmp)) or not replace(tmp,path) or fail=="verified":
		return false
	var old = fetch("worlds/current")
	if old is String and old.is_valid_identifier() and State.valid(fetch("worlds/"+old)):
		if not promote("worlds/previous",old):
			return false
	for key in State.IDS:
		if not promote("profiles/"+key+"_"+id,d.profiles[key]) or not promote("settings/"+key+"_"+id,d.profiles[key].settings):
			return false
	if fail=="pointer" or not promote("worlds/current",id):
		return false
	return true
