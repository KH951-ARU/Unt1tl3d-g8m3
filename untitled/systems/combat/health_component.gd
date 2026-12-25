class_name HealthComponent
extends Node

signal health_changed(current_armour: float, max_armour: float, current_shield: float, max_shield: float)
signal shield_broken
signal died

enum DamageType {IMPACT, ACID, FIRE, ICE, LIGHTNING }

var max_armor: float = 1000.0
var current_armor: float = 1000.0
var max_shield: float = 500.0
var current_shield: float = 500.0

var shield_regen_rate: float = 120.0
var shield_regen_delay: float = 3.5
var _regen_timer: float = 0.0
var _is_dead: bool = false

@rpc("any_peer", "call_local", "reliable")
func request_damage(amount: float, type: DamageType = DamageType.IMPACT) -> void:
	# Only the host (Peer 1, or local player in offline mode) applies authoritative damage
	if not multiplayer.is_server():
		return
	take_damage(amount, type)

func initialize_from_class(data: JavelinClassData) -> void:
	max_armor = data.max_armor
	current_armor = max_armor
	max_shield = data.max_shield
	current_shield = max_shield
	shield_regen_rate = data.shield_regen_rate
	shield_regen_delay = data.shield_regen_delay
	_is_dead = false
	_emit_update()

func _process(delta: float) -> void:
	if _is_dead or max_shield <= 0.0 or current_shield >= max_shield:
		return

	if _regen_timer > 0.0:
		_regen_timer -= delta
	else:
		current_shield = min(max_shield, current_shield + shield_regen_rate * delta)
		_emit_update()


func take_damage(amount: float, type: DamageType = DamageType.IMPACT) -> void:
	if _is_dead or amount <= 0.0:
		return
	
	_regen_timer = shield_regen_delay
	
		# 1. Damage Blue Shields first if active
	if current_shield > 0.0:
		var mult: float = _get_shield_multiplier(type)
		var final_dmg: float = amount * mult
		current_shield = max(0.0, current_shield - final_dmg)
		if current_shield == 0.0:
			shield_broken.emit()
		_emit_update()
		return

	# 2. Damage Yellow Armor when unshielded
	var armor_mult: float = _get_armor_multiplier(type)
	current_armor = max(0.0, current_armor - (amount * armor_mult))
	_emit_update()

	if current_armor <= 0.0:
		_is_dead = true
		died.emit()

func heal_armor(amount: float) -> void:
	if _is_dead:
		return
	current_armor = min(max_armor,current_armor + amount)
	_emit_update()

func _get_shield_multiplier(type: DamageType) -> float:
	match type:
		DamageType.LIGHTNING: return 1.5
		DamageType.ICE: return 1.25
		DamageType.IMPACT, DamageType.FIRE: return 0.75
		DamageType.ACID: return 0.5
	return 1.0

func _get_armor_multiplier(type: DamageType) -> float:
	match type:
		DamageType.LIGHTNING: return 0.5
		DamageType.FIRE: return 1.25
		DamageType.IMPACT, DamageType.ICE: return 0.75
		DamageType.ACID: return 1.5
	return 1.0 

func _emit_update() -> void:
	health_changed.emit(current_armor, max_armor, current_shield, max_shield)
