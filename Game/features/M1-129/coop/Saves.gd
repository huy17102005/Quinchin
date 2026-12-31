extends RefCounted
const State = preload("FarmState.gd")
var base := ""
var fail := ""
var staged: Callable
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
	if not f or f.get_length()<68 or f.get_length()>8388608:
		return null
	var bytes = f.get_buffer(f.get_length())
	f.close()
	var header = bytes.slice(0,64).get_string_from_ascii()
	var packet = bytes.slice(64)
	if packet.hex_encode().sha256_text()!=header:
		return null
	return bytes_to_var(packet)

func write(path, value):
	var buf = var_to_bytes(value)
	var f = FileAccess.open(base+path,FileAccess.WRITE)
	if not f:
		return false
	var ok = f.store_buffer(buf.hex_encode().sha256_text().to_ascii_buffer()) and f.store_buffer(buf)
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

func future(d) -> bool:
	return d is Dictionary and d.get("schema") is int and d.schema>State.SCHEMA

func has_newer_slot() -> bool:
	if base.is_empty():
		return false
	for name in ["current","previous"]:
		var ref = fetch("worlds/"+name)
		if ref is String and ref.is_valid_identifier() and future(fetch("worlds/"+ref)):
			return true
	return false

func load_world() -> Dictionary:
	error = ""
	if base.is_empty():
		return {}
	for name in ["current","previous"]:
		var ref = fetch("worlds/"+name)
		if ref is String and ref.is_valid_identifier():
			var d = fetch("worlds/"+ref)
			if future(d):
				error = "future"
				return {}
			var result = migrate(d)
			if result:
				return result
	for name in backups():
		var raw = fetch("backups/"+name)
		if future(raw):
			error = "future"
			return {}
		var result = migrate(raw)
		if result:
			return result
	return {}

func save(d,reason):
	error = ""
	if base.is_empty() or not reason in allowed or not State.valid(d):
		return false
	if has_newer_slot():
		error = "future"
		return false
	var id = "g"+unique()
	var path = "worlds/"+id
	var tmp = path+".tmp"
	if fail in ["no_space","permission"] or not write(tmp,d) or fail=="staged":
		return false
	if not State.valid(fetch(tmp)) or not replace(tmp,path) or fail=="verified":
		return false
	var old = fetch("worlds/current")
	if old is String and old.is_valid_identifier():
		var previous = fetch("worlds/"+old)
		if previous is Dictionary and previous.get("schema")==1 and not pin("schema1_"+unique(),migrate(previous)):
			return false
	if old is String and old.is_valid_identifier() and State.valid(fetch("worlds/"+old)):
		if not promote("backups/"+old,fetch("worlds/"+old)):
			return false
		if not promote("worlds/previous",old):
			return false
	for key in State.IDS:
		if not promote("profiles/"+key+"_"+id,d.profiles[key]) or not promote("settings/"+key+"_"+id,d.profiles[key].settings):
			return false
	if staged.is_valid():
		staged.call()
	if fail=="pointer" or not promote("worlds/current",id):
		return false
	rotate()
	return true

func pin(name: String,d) -> bool:
	var path = "milestones/"+name
	return not base.is_empty() and name.is_valid_identifier() and State.valid(d) and not FileAccess.file_exists(base+path) and promote(path,d)

func migrate(raw) -> Dictionary:
	if not raw is Dictionary or raw.get("schema") not in [1,State.SCHEMA]:
		return {}
	var copy = raw.duplicate(true)
	if copy.schema==1:
		copy.schema=State.SCHEMA
		copy.merge({"history":[],"processed":copy.get("day",0)})
	return copy if State.valid(copy) else {}

func backups():
	var names = Array(DirAccess.get_files_at(base+"backups")).filter(func(n):return n.begins_with("g") and n.is_valid_identifier())
	names.sort()
	names.reverse()
	return names

func rotate():
	var names = backups()
	var valid_count = 0
	for name in names:
		var backup = fetch("backups/"+name)
		if migrate(backup).is_empty():
			continue
		valid_count += 1
		if valid_count>10:
			DirAccess.remove_absolute(base+"backups/"+name)
	var keep = [fetch("worlds/current"),fetch("worlds/previous")]
	for name in DirAccess.get_files_at(base+"worlds"):
		if name.begins_with("g") and name.is_valid_identifier() and name not in keep and State.valid(fetch("worlds/"+name)):
			for id in State.IDS:
				for dir in ["profiles","settings"]:
					DirAccess.remove_absolute(base+dir+"/"+id+"_"+name)
			DirAccess.remove_absolute(base+"worlds/"+name)

# Previews carry a digest so that a changed entry cannot be restored by mistake.
func restore_source(folder: String, name: String, digest: String) -> Dictionary:
	if base.is_empty() or folder not in ["milestones","backups"] or not name.is_valid_identifier():
		return {}
	var data = migrate(fetch(folder+"/"+name))
	if data.is_empty() or var_to_bytes(data).hex_encode().sha256_text()!=digest:
		return {}
	return data

func restore_points(world: String, seed_value: int) -> Array:
	var points = []
	if base.is_empty() or has_newer_slot():
		return points
	for folder in ["backups","milestones"]:
		var names = backups() if folder=="backups" else Array(DirAccess.get_files_at(base+folder))
		if folder=="milestones":
			names.sort()
			names.reverse()
		for name in names:
			if not name.is_valid_identifier():
				continue
			var d = migrate(fetch(folder+"/"+name))
			if not d or d.world!=world or d.seed!=seed_value or d.scene!="":
				continue
			points.append({"folder":folder,"name":name,"day":d.day+1,"minutes":int(d.elapsed/1.25),
				"fund":d.fund,"progress":d.family.progress,"revision":d.revision,
				"digest":var_to_bytes(d).hex_encode().sha256_text()})
	return points
