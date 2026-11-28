extends Node3D
class_name OtkatFriendsNetwork

signal connection_status_changed(message: String, connected: bool)
signal room_members_changed(count: int)
signal chat_message_received(sender: String, message: String)

const DEFAULT_PORT := 24560
const MAX_PLAYERS := 12
const SEND_INTERVAL := 0.06

var send_timer := 0.0
var remote_avatars: Dictionary = {}
var connection_active := false
var room_host := false
var room_name := "OTKAT Room"
var room_password := ""
var authenticated_peers: Dictionary = {}

func _ready() -> void:
	set_process(true)
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connected_to_server.connect(_on_connected_to_server)
	multiplayer.connection_failed.connect(_on_connection_failed)
	multiplayer.server_disconnected.connect(_on_server_disconnected)

func host_room(port: int = DEFAULT_PORT, requested_room_name: String = "OTKAT Room", password: String = "") -> Error:
	leave_room(false)
	room_name = requested_room_name.strip_edges()
	if room_name.is_empty():
		room_name = "OTKAT Room"
	room_password = password
	authenticated_peers.clear()
	var peer := ENetMultiplayerPeer.new()
	var result := peer.create_server(port, MAX_PLAYERS - 1)
	if result != OK:
		connection_status_changed.emit("Не удалось открыть комнату. Проверь порт и разрешения сети.", false)
		return result
	multiplayer.multiplayer_peer = peer
	connection_active = true
	room_host = true
	connection_status_changed.emit("Комната «%s» создана. Передай друзьям IP, порт %d, название и пароль комнаты. Для интернета может понадобиться проброс UDP-порта." % [room_name, port], true)
	room_members_changed.emit(1)
	return OK

func join_room(address: String, port: int = DEFAULT_PORT, requested_room_name: String = "OTKAT Room", password: String = "") -> Error:
	leave_room(false)
	room_name = requested_room_name.strip_edges()
	room_password = password
	if room_name.is_empty():
		connection_status_changed.emit("Введи название комнаты.", false)
		return ERR_INVALID_PARAMETER
	var clean_address := address.strip_edges()
	if clean_address.is_empty():
		connection_status_changed.emit("Введи IP-адрес компьютера или телефона создателя комнаты.", false)
		return ERR_INVALID_PARAMETER
	var peer := ENetMultiplayerPeer.new()
	var result := peer.create_client(clean_address, port)
	if result != OK:
		connection_status_changed.emit("Не удалось начать подключение. Проверь IP и порт.", false)
		return result
	multiplayer.multiplayer_peer = peer
	room_host = false
	connection_status_changed.emit("Подключаемся к комнате…", false)
	return OK

func leave_room(announce: bool = true) -> void:
	if multiplayer.multiplayer_peer != null:
		multiplayer.multiplayer_peer.close()
		multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	for peer_id in remote_avatars.keys():
		_remove_avatar(int(peer_id))
	connection_active = false
	room_host = false
	room_name = "OTKAT Room"
	authenticated_peers.clear()
	room_members_changed.emit(0)
	if announce:
		connection_status_changed.emit("Ты вышел из комнаты.", false)

func _process(delta: float) -> void:
	if not connection_active or not is_instance_valid(get_parent()):
		return
	var game := get_parent()
	var local_player = game.get("player")
	if not is_instance_valid(local_player) or not bool(game.get("round_active")):
		return
	send_timer -= delta
	if send_timer > 0.0:
		return
	send_timer = SEND_INTERVAL
	var position: Vector3 = local_player.global_position
	var yaw: float = local_player.rotation.y
	if room_host:
		_apply_peer_state(1, position, yaw)
		rpc("_apply_peer_state", 1, position, yaw)
	else:
		rpc_id(1, "_submit_peer_state", position, yaw)

func _on_peer_connected(_peer_id: int) -> void:
	if room_host:
		room_members_changed.emit(authenticated_peers.size() + 1)

func _on_peer_disconnected(peer_id: int) -> void:
	_remove_avatar(peer_id)
	authenticated_peers.erase(peer_id)
	if room_host:
		var peer_ids: Array = [1]
		for id in authenticated_peers.keys():
			peer_ids.append(int(id))
		rpc("_receive_roster", peer_ids, room_name)
		rpc("_remove_remote_avatar", peer_id)
	room_members_changed.emit(authenticated_peers.size() + (1 if room_host else 0))

func _on_connected_to_server() -> void:
	connection_active = true
	connection_status_changed.emit("Подключено к комнате. Ожидаем список игроков…", true)
	rpc_id(1, "_authenticate", room_name, room_password)

func _on_connection_failed() -> void:
	leave_room(false)
	connection_status_changed.emit("Не удалось подключиться. Проверь IP, порт и доступность хоста.", false)

func _on_server_disconnected() -> void:
	leave_room(false)
	connection_status_changed.emit("Соединение с комнатой потеряно.", false)

@rpc("any_peer", "call_remote", "reliable")
func _authenticate(requested_room_name: String, password: String) -> void:
	if not room_host:
		return
	var sender := multiplayer.get_remote_sender_id()
	if requested_room_name != room_name or password != room_password:
		connection_status_changed.emit("Отклонено подключение: неверное название комнаты или пароль.", false)
		multiplayer.multiplayer_peer.disconnect_peer(sender)
		return
	authenticated_peers[sender] = true
	var peer_ids: Array = [1]
	for id in authenticated_peers.keys():
		peer_ids.append(int(id))
	_receive_roster(peer_ids, room_name)
	rpc("_receive_roster", peer_ids, room_name)
	room_members_changed.emit(peer_ids.size())

@rpc("authority", "call_remote", "reliable")
func _receive_roster(peer_ids: Array, received_room_name: String) -> void:
	room_name = received_room_name
	for peer_id in peer_ids:
		var id := int(peer_id)
		if id != multiplayer.get_unique_id():
			_spawn_avatar(id)
	connection_active = true
	connection_status_changed.emit("В комнате %d из %d игроков. Раунд можно начинать." % [peer_ids.size(), MAX_PLAYERS], true)
	room_members_changed.emit(peer_ids.size())

@rpc("any_peer", "call_remote", "unreliable")
func _submit_peer_state(position: Vector3, yaw: float) -> void:
	if not room_host:
		return
	var sender := multiplayer.get_remote_sender_id()
	if sender <= 1 or not authenticated_peers.has(sender):
		return
	_apply_peer_state(sender, position, yaw)
	rpc("_apply_peer_state", sender, position, yaw)

@rpc("authority", "call_remote", "unreliable")
func _apply_peer_state(peer_id: int, position: Vector3, yaw: float) -> void:
	if peer_id == multiplayer.get_unique_id():
		return
	var avatar := _spawn_avatar(peer_id)
	avatar.global_position = position
	avatar.rotation.y = yaw

@rpc("authority", "call_remote", "reliable")
func _begin_round_on_clients() -> void:
	if is_instance_valid(get_parent()):
		get_parent().call("_start_round", true)

@rpc("authority", "call_remote", "reliable")
func _remove_remote_avatar(peer_id: int) -> void:
	_remove_avatar(peer_id)

@rpc("any_peer", "call_remote", "reliable")
func _submit_chat_message(message: String) -> void:
	if not room_host:
		return
	var sender_id := multiplayer.get_remote_sender_id()
	if sender_id <= 1 or not authenticated_peers.has(sender_id):
		return
	var clean_message := message.strip_edges()
	if clean_message.is_empty():
		return
	clean_message = clean_message.substr(0, 180)
	var sender_name := "Игрок %d" % sender_id
	_receive_chat_message(sender_name, sender_id, clean_message)
	rpc("_receive_chat_message", sender_name, sender_id, clean_message)

@rpc("authority", "call_remote", "reliable")
func _receive_chat_message(sender: String, sender_id: int, message: String) -> void:
	chat_message_received.emit(sender, message)
	if remote_avatars.has(sender_id):
		var avatar = remote_avatars[sender_id]
		if is_instance_valid(avatar):
			var bubble := avatar.get_node_or_null("ChatBubble") as Label3D
			if bubble == null:
				bubble = Label3D.new()
				bubble.name = "ChatBubble"
				bubble.position.y = 2.85
				bubble.font_size = 24
				bubble.pixel_size = 0.009
				bubble.modulate = Color("#fff0c2")
				bubble.billboard = BaseMaterial3D.BILLBOARD_ENABLED
				avatar.add_child(bubble)
			bubble.text = message.substr(0, 48)
			bubble.visible = true
			var bubble_timer := get_tree().create_timer(4.0)
			bubble_timer.timeout.connect(func():
				if is_instance_valid(bubble):
					bubble.visible = false
			)

func send_chat_message(message: String) -> void:
	var clean_message := message.strip_edges()
	if clean_message.is_empty():
		return
	clean_message = clean_message.substr(0, 180)
	if not connection_active:
		chat_message_received.emit("Ты", clean_message)
	elif room_host:
		_receive_chat_message("Хост", 1, clean_message)
		rpc("_receive_chat_message", "Хост", 1, clean_message)
	else:
		rpc_id(1, "_submit_chat_message", clean_message)

func _spawn_avatar(peer_id: int) -> Node3D:
	if remote_avatars.has(peer_id) and is_instance_valid(remote_avatars[peer_id]):
		return remote_avatars[peer_id]
	var avatar := Node3D.new()
	avatar.name = "Friend_%d" % peer_id
	var body := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.34
	capsule.height = 1.7
	body.mesh = capsule
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("#58a6a0") if peer_id % 2 == 0 else Color("#8d78bd")
	material.roughness = 0.78
	body.material_override = material
	body.position.y = 0.86
	avatar.add_child(body)
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.23
	head_mesh.height = 0.46
	head.mesh = head_mesh
	var head_material := StandardMaterial3D.new()
	head_material.albedo_color = Color("#d4b28b")
	head.material_override = head_material
	head.position.y = 1.83
	avatar.add_child(head)
	var name_tag := Label3D.new()
	name_tag.text = "ИГРОК %d" % peer_id
	name_tag.position.y = 2.25
	name_tag.font_size = 30
	name_tag.pixel_size = 0.008
	name_tag.modulate = Color("#f3d16b")
	avatar.add_child(name_tag)
	add_child(avatar)
	remote_avatars[peer_id] = avatar
	return avatar

func _remove_avatar(peer_id: int) -> void:
	if not remote_avatars.has(peer_id):
		return
	var avatar = remote_avatars[peer_id]
	if is_instance_valid(avatar):
		avatar.queue_free()
	remote_avatars.erase(peer_id)
