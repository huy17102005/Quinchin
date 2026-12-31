extends RefCounted
const Wire = preload("Wire.gd")
const State = preload("FarmState.gd")
var socket: PacketPeerUDP
var rooms := {}
var target := ""
var port := 0

func open(enabled: bool, local_only: bool, discovery_port: int, listener: bool) -> int:
	close()
	if not enabled or discovery_port not in range(1024,65536):
		return ERR_INVALID_PARAMETER
	port = discovery_port
	target = "127.0.0.1" if local_only else "255.255.255.255"
	socket = PacketPeerUDP.new()
	socket.set_broadcast_enabled(not local_only)
	return socket.bind(port if listener else 0,"127.0.0.1" if local_only else "0.0.0.0")

func announce(seats: int):
	if socket and socket.is_bound():
		socket.set_dest_address(target,port)
		socket.put_packet(var_to_bytes({"room":"Quinchin Lab","seats":seats,"version":State.GAME}))

func observe(ip: String, msg, now: int):
	if not Wire.private_ip(ip) or not msg is Dictionary or msg.size()!=3:
		return
	if msg.get("room")=="Quinchin Lab" and msg.get("seats") in [0,1] and msg.get("version")==State.GAME:
		rooms[ip] = {"label":msg.room,"free":msg.seats,"expires":now+3500}

func poll(now: int) -> Dictionary:
	if socket and socket.is_bound():
		for i in mini(32,socket.get_available_packet_count()):
			var bytes := socket.get_packet()
			if bytes.size()<512:
				observe(socket.get_packet_ip(),bytes_to_var(bytes),now)
	for ip in rooms.keys():
		if now>=rooms[ip].expires:
			rooms.erase(ip)
	return rooms.duplicate(true)

func close():
	if socket:
		socket.close()
	socket = null
	rooms.clear()
