extends Node3D

@export var player_scene: PackedScene
@export_file("*.tscn") var expedition_scene_path: String = "res://levels/test_arena.tscn"

@onready var spawn_point: Marker3D = $SpawnPoint
@onready var prompt_label: Label = $HubUI/PromptLabel
@onready var forge_zone: Area3D = $Stations/ForgeZone
@onready var contract_zone: Area3D = $Stations/ContractBoardZone
@onready var launch_zone: Area3D = $Stations/LaunchBayZone

var active_station: String = ""

func _ready() -> void:
	prompt_label.visible = false
	spawn_player()

	forge_zone.body_entered.connect(_on_zone_entered.bind("forge", "Press [F] to open Forge"))
	forge_zone.body_exited.connect(_on_zone_exited.bind("forge"))

	contract_zone.body_entered.connect(_on_zone_entered.bind("contracts", "Press [F] to view Contracts"))
	contract_zone.body_exited.connect(_on_zone_exited.bind("contracts"))

	launch_zone.body_entered.connect(_on_zone_entered.bind("launch", "Press [F] to launch Expedition"))
	launch_zone.body_exited.connect(_on_zone_exited.bind("launch"))

func spawn_player() -> void:
	if player_scene == null:
		push_warning("Assign javelin.tscn to Hub.player_scene in the Inspector.")
		return
	var player := player_scene.instantiate()
	add_child(player)
	player.global_position = spawn_point.global_position
	if "flight_allowed" in player:
		player.flight_allowed = false

func _on_zone_entered(body: Node3D, station_id: String, text: String) -> void:
	if not body is CharacterBody3D:
		return
	active_station = station_id
	prompt_label.text = text
	prompt_label.visible = true

func _on_zone_exited(body: Node3D, station_id: String) -> void:
	if not body is CharacterBody3D or active_station != station_id:
		return
	active_station = ""
	prompt_label.visible = false

func _unhandled_input(event: InputEvent) -> void:
	if active_station == "" or not event.is_action_pressed("interact"):
		return

	match active_station:
		"forge":
			prompt_label.text = "Forge placeholder (loadout UI goes here)"
		"contracts":
			prompt_label.text = "Contract Board placeholder (mission list goes here)"
		"launch":
			if ResourceLoader.exists(expedition_scene_path):
				get_tree().change_scene_to_file(expedition_scene_path)
			else:
				prompt_label.text = "Missing scene: " + expedition_scene_path
