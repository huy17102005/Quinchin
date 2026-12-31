extends RefCounted
const State = preload("FarmState.gd")
var peer: ENetMultiplayerPeer
var pending := {}
var remote := 0
var owner := ""
var guest := ""
var transport: Callable
signal received(sender: int, msg: Dictionary)
signal dropped(id: int)
signal connected(id: int)

static func private_ip(ip: String) -> bool:
	if not ip.is_valid_ip_address() or ":" in ip:
		return false
	return ip=="127.0.0.1" or ip.begins_with("10.") or ip.begins_with("192.168.") or (ip.begins_with("172.") and int(ip.get_slice(".",1)) in range(16,32))

func start(host: bool, opts: Dictionary) -> int:
	var ip = opts.get("ip","127.0.0.1")
	var port = opts.get("port",0)
	if not ip is String or not private_ip(ip) or not port is int or port<1024 or port>65535:
		return ERR_INVALID_PARAMETER
	if ip!="127.0.0.1" and opts.get("lan")!=true:
		return ERR_UNAUTHORIZED
	peer = ENetMultiplayerPeer.new()
	peer.peer_connected.connect(func(id): connected.emit(id))
	peer.peer_disconnected.connect(func(id): dropped.emit(id))
	if host:
		peer.set_bind_ip(ip)
		return peer.create_server(port,2,2)
	return peer.create_client(ip,port,2)

func admit(sender: int, m: Dictionary) -> String:
	if m.get("protocol")!=State.PROTOCOL or m.get("game")!=State.GAME:
		return "version"
	if m.get("profile") not in State.IDS or m.profile==owner:
		return "profile"
	if remote or not pending.is_empty():
		return "full"
	if m.get("confirm")!=true:
		return "consent"
	pending = {"sender":sender,"profile":m.profile}
	return "pending"

func decide(yes: bool) -> int:
	var id = pending.get("sender",0)
	if id and yes:
		remote = id
		guest = pending.profile
	pending.clear()
	return id

func send(id: int, msg: Dictionary, motion := false):
	if transport.is_valid():
		transport.call(id,msg.duplicate(true),motion)
	elif peer and peer.get_connection_status()==MultiplayerPeer.CONNECTION_CONNECTED:
		peer.set_target_peer(id)
		peer.transfer_channel = 1 if motion else 0
		peer.transfer_mode = MultiplayerPeer.TRANSFER_MODE_UNRELIABLE_ORDERED if motion else MultiplayerPeer.TRANSFER_MODE_RELIABLE
		peer.put_packet(var_to_bytes(msg))

func pump():
	if not peer or peer.get_connection_status()==MultiplayerPeer.CONNECTION_DISCONNECTED:
		return
	peer.poll()
	if not peer or peer.get_connection_status()==MultiplayerPeer.CONNECTION_DISCONNECTED:
		return
	for i in mini(64,peer.get_available_packet_count()):
		if not peer:
			break
		var sender := peer.get_packet_peer()
		var bytes := peer.get_packet()
		if bytes.size() <= 1048576:
			var m = bytes_to_var(bytes)
			if m is Dictionary and m.get("type") is String:
				received.emit(sender,m)

func close():
	if peer:
		peer.close()
		peer = null
	remote = 0
	pending.clear()
	guest = ""
	transport = Callable()
