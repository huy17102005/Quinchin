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

func load_world() -> Dictionary:
	var v = fetch("worlds/current")
	return v if State.valid(v) else {}

func save(d,reason):
	if base.is_empty() or not reason in allowed or not State.valid(d):
		return false
	return write("worlds/current",d)
