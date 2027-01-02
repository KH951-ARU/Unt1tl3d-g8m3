class_name AbilityManager
extends Node

signal ability_equipped(slot: int, ability: AbilityData)
signal ability_used(slot: int, ability: AbilityData)
signal combo_triggered(combo_type: JavelinClassData.ComboBonus, position: Vector3)

@export var camera: Camera3D
@export var muzzle_point: Node3D

var slots: Array[AbilityData] = [null, null]
var _charges: Array[int] = [0, 0]
var _cooldown_timers: Array[float] = [0.0, 0.0]

func _process(delta: float) -> void:
	if not is_multiplayer_authority():
		return

	# Tick cooldowns and restore charges
	for i in 2:
		var ab := slots[i]
		if ab != null and _charges[i] < ab.max_charges:
			_cooldown_timers[i] -= delta
			if _cooldown_timers[i] <= 0.0:
				_charges[i] += 1
				_cooldown_timers[i] = ab.cooldown if _charges[i] < ab.max_charges else 0.0

	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return

	if Input.is_action_just_pressed("ability_1") or Input.is_key_pressed(KEY_Q):
		try_use_ability(0)
	if Input.is_action_just_pressed("ability_2") or Input.is_key_pressed(KEY_E):
		try_use_ability(1)

func equip_ability(slot: int, ability: AbilityData, archetype: JavelinClassData.Archetype) -> bool:
	if slot < 0 or slot > 1:
		return false
	if ability != null and not ability.can_equip(archetype, slot):
		return false

	slots[slot] = ability
	_charges[slot] = ability.max_charges if ability != null else 0
	_cooldown_timers[slot] = 0.0
	ability_equipped.emit(slot, ability)
	return true

func auto_equip_defaults_for_class(archetype: JavelinClassData.Archetype) -> void:
	for s in 2:
		if slots[s] == null or not slots[s].can_equip(archetype, s):
			for ab in ArmouryVault.owned_abilities:
				if ab.can_equip(archetype, s):
					equip_ability(s, ab, archetype)
					break

func try_use_ability(slot: int) -> void:
	var ab := slots[slot]
	if ab == null or _charges[slot] <= 0 or camera == null:
		return

	_charges[slot] -= 1
	if _cooldown_timers[slot] <= 0.0:
		_cooldown_timers[slot] = ab.cooldown
	ability_used.emit(slot, ab)

	# Aim point via camera raycast
	var space := camera.get_world_3d().direct_space_state
	var origin := camera.global_position
	var end_pos := origin + (-camera.global_basis.z * 60.0)
	var query := PhysicsRayQueryParameters3D.create(origin, end_pos)
	query.exclude = [get_parent()]
	var hit := space.intersect_ray(query)

	var impact_pos: Vector3 = hit["position"] if not hit.is_empty() else end_pos
	if ab.delivery_shape == AbilityData.DeliveryShape.SELF_AURA or ab.delivery_shape == AbilityData.DeliveryShape.AREA_SLAM:
		impact_pos = get_parent().global_position + (-get_parent().global_basis.z * 2.5)

	_apply_ability_hit(ab, impact_pos)

func _apply_ability_hit(ab: AbilityData, center: Vector3) -> void:
	var javelin := get_parent()
	var class_data: JavelinClassData = javelin.get("class_data")
	var combo_bonus: JavelinClassData.ComboBonus = class_data.combo_bonus if class_data != null else JavelinClassData.ComboBonus.IMPACT

	# Find all enemies / dummies within blast_radius
	for node in get_tree().get_nodes_in_group("damageable"):
		if not (node is Node3D) or node == javelin:
			continue
		if node.global_position.distance_to(center) <= ab.blast_radius:
			var hc: HealthComponent = node.get_node_or_null("HealthComponent")
			if hc == null:
				continue

			var dmg := ab.get_effective_damage()

			# Handle Primer & Detonator Combo Logic
			if ab.combo_tag == AbilityData.ComboTag.PRIMER:
				node.set_meta("primed_element", ab.damage_type)
				print("%s PRIMED with %s!" % [node.name, HealthComponent.DamageType.keys()[ab.damage_type]])
			elif ab.combo_tag == AbilityData.ComboTag.DETONATOR and node.has_meta("primed_element"):
				node.remove_meta("primed_element")
				dmg *= 2.25 # Combo detonation bonus multiplier
				combo_triggered.emit(combo_bonus, node.global_position)
				print("COMBO DETONATION (%s) on %s!" % [JavelinClassData.ComboBonus.keys()[combo_bonus], node.name])

			hc.request_damage.rpc_id(1, dmg, ab.damage_type)
