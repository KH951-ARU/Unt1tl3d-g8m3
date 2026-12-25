extends Node3D

@export var player_scene: PackedScene = preload("res://entities/javelin/javelin.tscn")
@export var spawn_origin: Vector3 = Vector3(0.0, 2.0, 0.0)

func _ready() -> void:
	# Fallback to offline mode if you press F6 directly inside a test level
	if NetworkManager.connected_peers.is_empty():
		NetworkManager.start_offline()

	if multiplayer.is_server():
		NetworkManager.player_connected.connect(_spawn_player)
		NetworkManager.player_disconnected.connect(_despawn_player)
		for peer_id in NetworkManager.connected_peers:
			_spawn_player(peer_id)

func _spawn_player(peer_id: int) -> void:
	var players_root := get_node("Players")
	if players_root.has_node(str(peer_id)):
		return

	var javelin := player_scene.instantiate()
	javelin.name = str(peer_id) # Name matches peer_id so _enter_tree() assigns authority
	players_root.add_child(javelin, true)
	var offset := Vector3((peer_id % 4) * 2.5, 0.0, 0.0)
	javelin.global_position = spawn_origin + offset

func _despawn_player(peer_id: int) -> void:
	var players_root := get_node("Players")
	var javelin := players_root.get_node_or_null(str(peer_id))
	if javelin != null:
		javelin.queue_free()
