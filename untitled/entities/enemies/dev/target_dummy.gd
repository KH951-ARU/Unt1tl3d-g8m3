extends StaticBody3D

const LOOT_DROP_SCENE: PackedScene = preload("res://entities/loot engram/loot_engram.tscn")

@export var max_armor: float = 600.0
@export var max_shield: float = 300.0
@export var respawn_delay: float = 3.0

@onready var health: HealthComponent = $HealthComponent
@onready var status_label: Label3D = $StatusLabel

func _ready() -> void:
	health.health_changed.connect(_on_health_changed)
	health.shield_broken.connect(_on_shield_broken)
	health.died.connect(_on_died)
	_reset_dummy()

func _set_collisions_disabled(is_disabled: bool) -> void:
	for shape in find_children("*", "CollisionShape3D", true, false):
		shape.disabled = is_disabled

func _reset_dummy() -> void:
	visible = true
	_set_collisions_disabled(false)

	health.max_armor = max_armor
	health.current_armor = max_armor
	health.max_shield = max_shield
	health.current_shield = max_shield
	health.shield_regen_rate = 60.0
	health.shield_regen_delay = 4.0
	health._is_dead = false
	_on_health_changed(max_armor, max_armor, max_shield, max_shield)

func _on_health_changed(cur_armor: float, m_armor: float, cur_shield: float, m_shield: float) -> void:
	status_label.text = "Shield: %d / %d\nArmor: %d / %d" % [
		int(cur_shield), int(m_shield), int(cur_armor), int(m_armor)
	]
	status_label.modulate = Color(0.35, 0.75, 1.0) if cur_shield > 0.0 else Color(1.0, 0.85, 0.25)

func _on_shield_broken() -> void:
	print("%s shield broken!" % name)

func _on_died() -> void:
	status_label.text = "DESTROYED"
	status_label.modulate = Color(1.0, 0.3, 0.3)
	_set_collisions_disabled(true)
	visible = false

	# Spawn and pop the loot engram
	var engram: LootEngram = LOOT_DROP_SCENE.instantiate()
	engram.weapon_data = WeaponData.roll_random_weapon()
	get_tree().current_scene.add_child(engram)
	engram.global_position = global_position + Vector3(0.0, 1.2, 0.0)

	await get_tree().create_timer(respawn_delay).timeout
	_reset_dummy()
