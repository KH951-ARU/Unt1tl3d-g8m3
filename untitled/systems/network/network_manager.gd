extends Node

signal player_connected(peer_id: int)
signal player_disconnected(peer_id: int)
signal server_disconnected
signal connection_failed

const DEFAULT_PORT: int = 7777
const MAX_PLAYERS: int = 4 # Matches Anthem's 4-Javelin squad size

var is_offline: bool = true
var connected_peers: Array[int] = []

func _ready() -> void:
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connected_to_server.connect(_on_connected_to_server)
	multiplayer.connection_failed.connect(_on_connection_failed)
	multiplayer.server_disconnected.connect(_on_server_disconnected)

## Starts local single-player with zero internet or open ports
func start_offline() -> void:
	disconnect_network()
	is_offline = true
	connected_peers = [1]
	player_connected.emit(1)
	print("NetworkManager: Started in OFFLINE mode (Peer 1).")

## Starts a client-hosted listen server (Host plays as Peer 1)
func host_game(port: int = DEFAULT_PORT) -> Error:
	disconnect_network()
	var peer := ENetMultiplayerPeer.new()
	var err := peer.create_server(port, MAX_PLAYERS)
	if err != OK:
		push_error("NetworkManager: Failed to host on port %d (Error %d)" % [port, err])
		return err

	multiplayer.multiplayer_peer = peer
	is_offline = false
	connected_peers = [1]
	player_connected.emit(1)
	print("NetworkManager: Hosting squad on port %d." % port)
	return OK

## Joins a friend's hosted session over LAN or IP
func join_game(ip_address: String, port: int = DEFAULT_PORT) -> Error:
	disconnect_network()
	var peer := ENetMultiplayerPeer.new()
	var err := peer.create_client(ip_address, port)
	if err != OK:
		push_error("NetworkManager: Failed to connect to %s:%d" % [ip_address, port])
		return err

	multiplayer.multiplayer_peer = peer
	is_offline = false
	print("NetworkManager: Connecting to %s:%d..." % [ip_address, port])
	return OK

func disconnect_network() -> void:
	if multiplayer.multiplayer_peer != null and not (multiplayer.multiplayer_peer is OfflineMultiplayerPeer):
		multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	connected_peers.clear()
	is_offline = true

func _on_peer_connected(id: int) -> void:
	if not id in connected_peers:
		connected_peers.append(id)
	print("NetworkManager: Javelin joined (Peer %d)" % id)
	player_connected.emit(id)

func _on_peer_disconnected(id: int) -> void:
	connected_peers.erase(id)
	print("NetworkManager: Javelin left (Peer %d)" % id)
	player_disconnected.emit(id)

func _on_connected_to_server() -> void:
	var my_id := multiplayer.get_unique_id()
	connected_peers = [1, my_id]
	print("NetworkManager: Connected to host as Peer %d" % my_id)
	player_connected.emit(my_id)

func _on_connection_failed() -> void:
	disconnect_network()
	connection_failed.emit()

func _on_server_disconnected() -> void:
	disconnect_network()
	server_disconnected.emit()
