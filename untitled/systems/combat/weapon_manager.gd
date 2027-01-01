class_name WeaponManager
extends Node

signal weapon_switched(slot_index: int, weapon: WeaponData)
signal ammo_changed(current_mag: int, reserve_ammo: int)
signal reload_started(duration: float)
signal hit_confirmed(target: Node, damage: float, is_crit: bool)
signal weapon_looted(weapon: WeaponData)

@export var primary_weapon: WeaponData
@export var secondary_weapon: WeaponData
@export var camera: Camera3D
@export var muzzle_point: Node3D
@export var camera_pivot: Node3D
@export var weapon_holder: Node3D
@export var muzzle_light: OmniLight3D
@export var muzzle_flash: MeshInstance3D

@export_group("Recoil & Muzzle Flash")
@export var vertical_recoil_deg: float = 1.15
@export var horizontal_recoil_deg: float = 0.45
@export var weapon_kickback: float = 0.08
@export var recoil_recovery_speed: float = 12.0
@export var muzzle_flash_duration: float = 0.045

@export var spring_arm: SpringArm3D

@export_group("Third-Person ADS")
@export var ads_speed: float = 12.0
@export var ads_shoulder_offset: Vector3 = Vector3(0.65, 0.15, -0.75) # Shifts over right shoulder & closer
@export var ads_sensitivity_multiplier: float = 0.6
@export var scope_overlay: CanvasLayer


var is_aiming: bool = false
var _hip_fov: float = 75.0
var _hip_arm_pos: Vector3 = Vector3.ZERO
var _recoil_offset: Vector2 = Vector2.ZERO
var _kickback_offset: float = 0.0
var _weapon_base_pos: Vector3 = Vector3.ZERO
var _flash_timer: float = 0.0

var _slots: Array[WeaponData] = [null, null]
var _mag_ammo: Array[int] = [0, 0]
var _reserve_ammo: Array[int] = [0, 0]

var active_slot: int = 0
var _fire_cooldown: float = 0.0
var _reload_timer: float = 0.0
var _is_reloading: bool = false
var _trigger_released: bool = true
var _prev_tab_down: bool = false
var _prev_reload_down: bool = false

func _ready() -> void:
	equip_weapon(0, primary_weapon)
	equip_weapon(1, secondary_weapon)
	switch_slot(0)

	if weapon_holder != null:
		_weapon_base_pos = weapon_holder.position
	if muzzle_light != null:
		muzzle_light.visible = false
	if muzzle_flash != null:
		muzzle_flash.visible = false
	if camera != null:
		_hip_fov = camera.fov
	if spring_arm != null:
		_hip_arm_pos = spring_arm.position


func equip_weapon(slot: int, data: WeaponData, archetype: int = -1, is_loot: bool = false) -> bool:
	if slot < 0 or slot > 1:
		return false
	if data != null and archetype != -1 and not data.can_equip(archetype as JavelinClassData.Archetype):
		push_warning("%s cannot be equipped by this Javelin class." % data.weapon_name)
		return false

	_slots[slot] = data
	_mag_ammo[slot] = data.magazine_size if data != null else 0
	_reserve_ammo[slot] = data.max_reserve_ammo if data != null else 0

	if slot == active_slot:
		_is_reloading = false
		weapon_switched.emit(active_slot, data)
		_emit_ammo()

	if is_loot and data != null:
		weapon_looted.emit(data)
	return true


func validate_for_archetype(archetype: JavelinClassData.Archetype) -> void:
	for slot in 2:
		if _slots[slot] != null and not _slots[slot].can_equip(archetype):
			push_warning("Unequipped %s (restricted for current class)." % _slots[slot].weapon_name)
			equip_weapon(slot, null)
	if _slots[active_slot] == null and _slots[1 - active_slot] != null:
		switch_slot(1 - active_slot)

func switch_slot(new_slot: int) -> void:
	if new_slot < 0 or new_slot > 1 or _slots[new_slot] == null:
		return
	active_slot = new_slot
	_is_reloading = false
	_fire_cooldown = 0.15
	weapon_switched.emit(active_slot, get_active_weapon())
	_emit_ammo()
	print("Switched to slot %d: %s" % [active_slot + 1, get_active_weapon().weapon_name])

func get_active_weapon() -> WeaponData:
	return _slots[active_slot]

func _process(delta: float) -> void:
	# Run flash countdown on ALL peers so remote muzzle flashes turn off properly
	_update_flash_timer(delta)
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED: return
	if not is_multiplayer_authority():
		return

	_update_recoil(delta)
	_update_ads(delta)
	var weapon := get_active_weapon()
	if weapon == null:
		return

	if Input.is_physical_key_pressed(KEY_F2) and _trigger_released:
		_trigger_released = false
		var next_rarity: int = (weapon.rarity + 1) % WeaponData.Rarity.size()
		var upgraded := WeaponFactory.roll_weapon_variant(weapon, next_rarity as WeaponData.Rarity)
		equip_weapon(active_slot, upgraded)
		return


	if _fire_cooldown > 0.0:
		_fire_cooldown -= delta

	if _is_reloading:
		_reload_timer -= delta
		if _reload_timer <= 0.0:
			_finish_reload()
		return

	if _just_pressed(&"reload", KEY_R, true):
		start_reload()
		return

	if _just_pressed(&"swap_weapon", KEY_TAB, false):
		switch_slot(1 - active_slot)
		return

	var firing := _is_firing()
	if not firing:
		_trigger_released = true
		return

	if weapon.fire_mode == WeaponData.FireMode.SEMI_AUTO and not _trigger_released:
		return

	if _fire_cooldown <= 0.0:
		_trigger_released = false
		_fire_shot(weapon)

func _fire_shot(weapon: WeaponData) -> void:
	if _mag_ammo[active_slot] <= 0:
		start_reload()
		return

	_mag_ammo[active_slot] -= 1
	_fire_cooldown = 1.0 / max(weapon.fire_rate, 0.1)
	_emit_ammo()
	_trigger_local_recoil(weapon)

	# Broadcast muzzle flash once per shot across all peers (including self)
	_rpc_play_muzzle_flash.rpc(weapon.damage_type)

	for i in weapon.pellets_per_shot:
		_perform_raycast(weapon)

	if _mag_ammo[active_slot] == 0 and _reserve_ammo[active_slot] > 0:
		start_reload()

func _perform_raycast(weapon: WeaponData) -> void:
	if camera == null:
		return



	var space_state := camera.get_world_3d().direct_space_state
	var origin := camera.global_position
	var forward := -camera.global_basis.z

	var effective_spread: float = weapon.spread_degrees * (weapon.ads_spread_multiplier if is_aiming else 1.0)
	var spread_rad := deg_to_rad(weapon.spread_degrees)
	var dir := forward.rotated(camera.global_basis.x, randf_range(-spread_rad, spread_rad))
	dir = dir.rotated(camera.global_basis.y, randf_range(-spread_rad, spread_rad)).normalized()

	var end_pos := origin + dir * weapon.max_range
	var query := PhysicsRayQueryParameters3D.create(origin, end_pos)
	query.exclude = [get_parent()]
	var hit := space_state.intersect_ray(query)

	var tracer_start := muzzle_point.global_position if muzzle_point != null else origin + camera.global_basis.x * 0.35 - camera.global_basis.y * 0.25
	var tracer_end: Vector3 = hit["position"] if not hit.is_empty() else end_pos

	if hit.is_empty():
		_rpc_play_shot_vfx.rpc(tracer_start, tracer_end, weapon.damage_type, false, Vector3.UP, false, false)
		return

	var collider: Node = hit["collider"]
	var is_crit: bool = collider.is_in_group("weak_point")
	var target_root: Node = collider.get_parent() if is_crit else collider
	var dmg: float = weapon.calculate_shot_damage(is_crit)

	var health_comp: HealthComponent = target_root.get_node_or_null("HealthComponent")
	var hit_shield := false
	if health_comp != null:
		hit_shield = health_comp.current_shield > 0.0
		health_comp.request_damage.rpc_id(1, dmg, weapon.damage_type)
		hit_confirmed.emit(target_root, dmg, is_crit)
		print("Hit %s for %.1f%s" % [target_root.name, dmg, " (CRIT)" if is_crit else ""])

	_rpc_play_shot_vfx.rpc(tracer_start, tracer_end, weapon.damage_type, true, hit["normal"], is_crit, hit_shield)

@rpc("authority", "call_local", "unreliable")
func _rpc_play_muzzle_flash(dmg_type: int) -> void:
	var flash_color := _get_element_color(dmg_type as HealthComponent.DamageType)
	if muzzle_light != null:
		muzzle_light.light_color = flash_color
		muzzle_light.visible = true
	if muzzle_flash != null:
		muzzle_flash.rotation.z = randf_range(0.0, TAU)
		muzzle_flash.visible = true
	_flash_timer = muzzle_flash_duration

@rpc("authority", "call_local", "unreliable")
func _rpc_play_shot_vfx(from_pos: Vector3, to_pos: Vector3, dmg_type: int, did_hit: bool, normal: Vector3, is_crit: bool, hit_shield: bool) -> void:
	_spawn_tracer(from_pos, to_pos, dmg_type as HealthComponent.DamageType)
	if did_hit:
		_spawn_impact_sparks(to_pos, normal, is_crit, hit_shield)

func _spawn_tracer(from_pos: Vector3, to_pos: Vector3, dmg_type: HealthComponent.DamageType) -> void:
	var mesh_instance := MeshInstance3D.new()
	var imm_mesh := ImmediateMesh.new()
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = _get_element_color(dmg_type)

	imm_mesh.surface_begin(Mesh.PRIMITIVE_LINES, mat)
	imm_mesh.surface_add_vertex(from_pos)
	imm_mesh.surface_add_vertex(to_pos)
	imm_mesh.surface_end()

	mesh_instance.mesh = imm_mesh
	get_tree().current_scene.add_child(mesh_instance)

	await get_tree().create_timer(0.05).timeout
	if is_instance_valid(mesh_instance):
		mesh_instance.queue_free()

func _spawn_impact_sparks(pos: Vector3, normal: Vector3, is_crit: bool, hit_shield: bool) -> void:
	var particles := CPUParticles3D.new()
	particles.emitting = false
	particles.one_shot = true
	particles.explosiveness = 1.0
	particles.amount = 10 if is_crit else 6
	particles.lifetime = 0.25
	particles.direction = normal
	particles.spread = 55.0
	particles.initial_velocity_min = 3.0
	particles.initial_velocity_max = 7.0
	particles.gravity = Vector3(0.0, -9.8, 0.0)

	var quad := QuadMesh.new()
	quad.size = Vector2(0.08, 0.08)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	if is_crit:
		mat.albedo_color = Color(1.0, 0.85, 0.1)   # Gold crit sparks
	elif hit_shield:
		mat.albedo_color = Color(0.2, 0.8, 1.0)    # Cyan shield sparks
	else:
		mat.albedo_color = Color(1.0, 0.55, 0.2)   # Orange armor/wall sparks
	quad.material = mat
	particles.mesh = quad

	get_tree().current_scene.add_child(particles)
	particles.global_position = pos
	particles.emitting = true

	await get_tree().create_timer(0.35).timeout
	if is_instance_valid(particles):
		particles.queue_free()

func _get_element_color(dmg_type: HealthComponent.DamageType) -> Color:
	match dmg_type:
		HealthComponent.DamageType.LIGHTNING: return Color(0.35, 0.8, 1.0)
		HealthComponent.DamageType.FIRE: return Color(1.0, 0.4, 0.1)
		HealthComponent.DamageType.ICE: return Color(0.6, 0.95, 1.0)
		HealthComponent.DamageType.ACID: return Color(0.4, 1.0, 0.25)
	return Color(1.0, 0.92, 0.65)

func start_reload() -> void:
	var weapon := get_active_weapon()
	if weapon == null or _is_reloading:
		return
	if _mag_ammo[active_slot] >= weapon.magazine_size or _reserve_ammo[active_slot] <= 0:
		return

	_is_reloading = true
	_reload_timer = weapon.reload_time
	reload_started.emit(weapon.reload_time)
	print("Reloading %s..." % weapon.weapon_name)

func _finish_reload() -> void:
	var weapon := get_active_weapon()
	_is_reloading = false
	if weapon == null:
		return

	var needed: int = weapon.magazine_size - _mag_ammo[active_slot]
	var loaded: int = min(needed, _reserve_ammo[active_slot])
	_mag_ammo[active_slot] += loaded
	_reserve_ammo[active_slot] -= loaded
	_emit_ammo()

func _is_firing() -> bool:
	if InputMap.has_action(&"fire") and not InputMap.action_get_events(&"fire").is_empty():
		return Input.is_action_pressed(&"fire")
	return Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)

func _just_pressed(action: StringName, fallback_key: Key, is_reload: bool) -> bool:
	var down_now: bool = Input.is_physical_key_pressed(fallback_key)
	var was_down: bool = _prev_reload_down if is_reload else _prev_tab_down
	if is_reload:
		_prev_reload_down = down_now
	else:
		_prev_tab_down = down_now

	if InputMap.has_action(action) and not InputMap.action_get_events(action).is_empty():
		return Input.is_action_just_pressed(action)
	return down_now and not was_down

func _emit_ammo() -> void:
	ammo_changed.emit(_mag_ammo[active_slot], _reserve_ammo[active_slot])

func _trigger_local_recoil(weapon: WeaponData) -> void:
	
	var scale_mult: float = 1.8 if weapon.pellets_per_shot > 1 else 1.0
	var kick_x: float = deg_to_rad(vertical_recoil_deg * scale_mult)
	var kick_y: float = deg_to_rad(randf_range(-horizontal_recoil_deg, horizontal_recoil_deg) * scale_mult)
	var ads_mult: float = weapon.ads_recoil_multiplier if is_aiming else 1.0
	


	_recoil_offset += Vector2(kick_x, kick_y)
	_kickback_offset = min(_kickback_offset + weapon_kickback * scale_mult, 0.22)

	if camera_pivot != null:
		camera_pivot.rotate_x(kick_x)
		camera_pivot.rotation.x = clamp(camera_pivot.rotation.x, deg_to_rad(-70.0), deg_to_rad(70.0))
	if get_parent() is Node3D:
		get_parent().rotate_y(kick_y)

func _update_flash_timer(delta: float) -> void:
	if _flash_timer > 0.0:
		_flash_timer -= delta
		if _flash_timer <= 0.0:
			if muzzle_light != null:
				muzzle_light.visible = false
			if muzzle_flash != null:
				muzzle_flash.visible = false

func _update_recoil(delta: float) -> void:
	if _recoil_offset.length_squared() > 0.000001:
		var recover_step: Vector2 = _recoil_offset.lerp(Vector2.ZERO, recoil_recovery_speed * delta)
		var diff: Vector2 = _recoil_offset - recover_step
		_recoil_offset = recover_step

		if camera_pivot != null:
			camera_pivot.rotate_x(-diff.x)
			camera_pivot.rotation.x = clamp(camera_pivot.rotation.x, deg_to_rad(-70.0), deg_to_rad(70.0))
		if get_parent() is Node3D:
			get_parent().rotate_y(-diff.y)

	if weapon_holder != null:
		_kickback_offset = move_toward(_kickback_offset, 0.0, recoil_recovery_speed * 0.04 * delta)
		weapon_holder.position = _weapon_base_pos + Vector3(0.0, _kickback_offset * 0.15, _kickback_offset)

func _update_ads(delta: float) -> void:
	var weapon := get_active_weapon()
	is_aiming = (weapon != null) and (not _is_reloading) and _is_aim_pressed()

	var target_fov: float = weapon.ads_fov if (is_aiming and weapon != null) else _hip_fov
	var target_arm_pos: Vector3 = (_hip_arm_pos + ads_shoulder_offset) if is_aiming else _hip_arm_pos

	if camera != null:
		camera.fov = lerp(camera.fov, target_fov, ads_speed * delta)
	if spring_arm != null:
		spring_arm.position = spring_arm.position.lerp(target_arm_pos, ads_speed * delta)

	# Toggle Sniper Scope Overlay & hide 3D rifle mesh when zoomed in
	var is_sniper := weapon != null and weapon.category == WeaponData.WeaponCategory.SNIPER_RIFLE
	var show_scope := is_aiming and is_sniper and camera != null and camera.fov <= (weapon.ads_fov + 12.0)

	if scope_overlay != null:
		scope_overlay.visible = show_scope
	if weapon_holder != null:
		weapon_holder.visible = not show_scope

func _is_aim_pressed() -> bool:
	if InputMap.has_action(&"aim") and not InputMap.action_get_events(&"aim").is_empty():
		return Input.is_action_pressed(&"aim")
	return Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)
