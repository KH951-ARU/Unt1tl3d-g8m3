extends CharacterBody3D

enum MoveState { GROUND, FLIGHT, HOVER }

@export var flight_allowed: bool = true
@export var class_data: JavelinClassData

@export_group("Ground Movement")
@export var walk_speed: float = 8.0
@export var jump_velocity: float = 9.0
@export var gravity: float = 22.0

@export_group("Flight & Hover")
@export var flight_speed: float = 24.0
@export var hover_speed: float = 9.0
@export var vertical_thrust: float = 8.0
@export var acceleration: float = 10.0

@export_group("Thruster Heat")
@export var max_heat: float = 100.0
@export var flight_heat_per_sec: float = 14.0
@export var hover_heat_per_sec: float = 9.0
@export var cool_per_sec: float = 28.0
@export var overheat_resume_threshold: float = 25.0

@export_group("Camera")
@export var mouse_sensitivity: float = 0.0025

@export_group("Aim & Scope Settings")
@export var default_fov: float = 75.0
@export var sniper_zoom_fov: float = 20.0
@export var zoom_speed: float = 12.0
@export var aim_sensitivity_multiplier: float = 0.35

@onready var camera_pivot: Node3D = $CameraPivot
@onready var camera: Camera3D = $CameraPivot/SpringArm3D/Camera3D
@onready var health: HealthComponent = get_node_or_null("HealthComponent")
@onready var weapons: WeaponManager = get_node_or_null("WeaponManager")
@onready var scope_overlay: CanvasLayer = $ScopeOverlay
@onready var weapon_model: Node3D = $Head/Camera3D/SniperRifle

@export_storage var state: MoveState = MoveState.GROUND
@export_storage var overheated: bool = false

var heat: float = 0.0
var in_cooling_water: bool = false

var _prev_fallback_down: Dictionary = {}
var _takeoff_grace: float = 0.0
var _jumps_used: int = 0
var _max_jumps: int = 1
var _hover_heat_mult: float = 1.0

var is_sniper_equipped: bool = true # Link this to your weapon manager
var is_aiming: bool = false

func _enter_tree() -> void:
	set_multiplayer_authority(name.to_int())

func _ready() -> void:
	if class_data != null:
		apply_class_data(class_data)
	else:
		push_warning("Javelin: No class_data assigned in Inspector; using default stats.")

	if not is_multiplayer_authority():
		camera.current = false
		var hud := get_node_or_null("CombatHUD")
		if hud != null:
			hud.visible = false
		set_physics_process(false)
		set_process_unhandled_input(false)
		return

	camera.current = true
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
func _process(delta: float) -> void:
	handle_aiming(delta)

func apply_class_data(data: JavelinClassData) -> void:
	if data == null:
		return
	class_data = data
	walk_speed = data.walk_speed
	flight_speed = data.flight_speed
	_max_jumps = max(data.max_jumps, 1)
	_hover_heat_mult = data.hover_heat_multiplier

	if health != null:
		health.initialize_from_class(data)
	else:
		push_warning("Javelin: HealthComponent child node not found.")

	if weapons != null:
		weapons.validate_for_archetype(data.archetype)

	print("Equipped Javelin class: %s" % data.class_name_str)

func _unhandled_input(event: InputEvent) -> void:
	if not is_multiplayer_authority():
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var sens: float = mouse_sensitivity
		if weapons != null and weapons.is_aiming:
			sens *= weapons.ads_sensitivity_multiplier
		rotate_y(-event.relative.x * sens)
		camera_pivot.rotate_x(-event.relative.y * sens)
		camera_pivot.rotation.x = clamp(camera_pivot.rotation.x, deg_to_rad(-70.0), deg_to_rad(70.0))

	if event is InputEventMouseButton and event.pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sensitivity)
		camera_pivot.rotate_x(-event.relative.y * mouse_sensitivity)
		camera_pivot.rotation.x = clamp(camera_pivot.rotation.x, deg_to_rad(-70.0), deg_to_rad(70.0))

	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	if weapons != null and weapons.is_aiming and state == MoveState.FLIGHT:
		_set_state(MoveState.HOVER, "ADS air brake")


func _physics_process(delta: float) -> void:
	if _takeoff_grace > 0.0:
		_takeoff_grace = max(0.0, _takeoff_grace - delta)

	_handle_mode_toggles()
	update_heat(delta)

	match state:
		MoveState.GROUND:
			process_ground(delta)
		MoveState.FLIGHT:
			process_flight(delta)
		MoveState.HOVER:
			process_hover(delta)

	move_and_slide()

	if _takeoff_grace <= 0.0 and is_on_floor() and state != MoveState.GROUND and velocity.y <= 0.0:
		_set_state(MoveState.GROUND, "landed")

func _handle_mode_toggles() -> void:
	if _action_just_pressed(&"toggle_flight", KEY_SHIFT):
		if flight_allowed and not overheated:
			var next_state := MoveState.GROUND if state == MoveState.FLIGHT else MoveState.FLIGHT
			_set_state(next_state, "flight toggle")

	if _action_just_pressed(&"toggle_hover", KEY_C):
		if flight_allowed and not overheated:
			var next_state := MoveState.GROUND if state == MoveState.HOVER else MoveState.HOVER
			_set_state(next_state, "hover toggle")

func _set_state(new_state: MoveState, reason: String = "") -> void:
	if new_state == state:
		return
	var old_name: String = MoveState.keys()[state]
	var new_name: String = MoveState.keys()[new_state]
	state = new_state

	if new_state == MoveState.HOVER or new_state == MoveState.FLIGHT:
		_takeoff_grace = 0.25
		if is_on_floor():
			velocity.y = max(velocity.y, 6.0)

	print("Mode changed: %s -> %s (%s)" % [old_name, new_name, reason])

func process_ground(delta: float) -> void:
	if is_on_floor():
		_jumps_used = 0
	else:
		velocity.y -= gravity * delta

	if _action_just_pressed(&"jump", KEY_SPACE) and _jumps_used < _max_jumps:
		velocity.y = jump_velocity
		_jumps_used += 1

	var input_dir: Vector2 = _get_move_vector()
	var wish_dir: Vector3 = (global_basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()
	velocity.x = move_toward(velocity.x, wish_dir.x * walk_speed, acceleration * 4.0 * delta)
	velocity.z = move_toward(velocity.z, wish_dir.z * walk_speed, acceleration * 4.0 * delta)

func process_flight(delta: float) -> void:
	var input_dir: Vector2 = _get_move_vector()
	var cam_basis: Basis = camera.global_basis
	var steer: Vector3 = (-cam_basis.z) * max(-input_dir.y, 0.35) + cam_basis.x * input_dir.x
	velocity = velocity.lerp(steer.normalized() * flight_speed, acceleration * delta)

func process_hover(delta: float) -> void:
	var input_dir: Vector2 = _get_move_vector()
	var wish_dir: Vector3 = (global_basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()
	var up: float = 1.0 if _action_pressed(&"ascend", KEY_E) else 0.0
	var down: float = 1.0 if _action_pressed(&"descend", KEY_Q) else 0.0
	var target_y: float = (up - down) * vertical_thrust
	velocity.x = lerp(velocity.x, wish_dir.x * hover_speed, acceleration * delta)
	velocity.z = lerp(velocity.z, wish_dir.z * hover_speed, acceleration * delta)
	velocity.y = move_toward(velocity.y, target_y, vertical_thrust * 6.0 * delta)

func update_heat(delta: float) -> void:
	if state == MoveState.FLIGHT:
		heat = min(max_heat, heat + flight_heat_per_sec * (0.25 if in_cooling_water else 1.0) * delta)
	elif state == MoveState.HOVER:
		heat = min(max_heat, heat + hover_heat_per_sec * _hover_heat_mult * (0.25 if in_cooling_water else 1.0) * delta)
	else:
		heat = max(0.0, heat - cool_per_sec * (2.0 if in_cooling_water else 1.0) * delta)

	if heat >= max_heat and not overheated:
		overheated = true
		_set_state(MoveState.GROUND, "overheated")
	elif overheated and heat <= overheat_resume_threshold:
		overheated = false

func _get_move_vector() -> Vector2:
	var x: float = (1.0 if _action_pressed(&"move_right", KEY_D) else 0.0) - (1.0 if _action_pressed(&"move_left", KEY_A) else 0.0)
	var y: float = (1.0 if _action_pressed(&"move_back", KEY_S) else 0.0) - (1.0 if _action_pressed(&"move_forward", KEY_W) else 0.0)
	return Vector2(x, y).limit_length(1.0)

func _action_pressed(action: StringName, fallback_key: Key) -> bool:
	if InputMap.has_action(action) and not InputMap.action_get_events(action).is_empty():
		return Input.is_action_pressed(action)
	return Input.is_physical_key_pressed(fallback_key)

func _action_just_pressed(action: StringName, fallback_key: Key) -> bool:
	var down_now: bool = Input.is_physical_key_pressed(fallback_key)
	var was_down: bool = _prev_fallback_down.get(fallback_key, false)
	_prev_fallback_down[fallback_key] = down_now

	if InputMap.has_action(action) and not InputMap.action_get_events(action).is_empty():
		return Input.is_action_just_pressed(action)
	return down_now and not was_down

func handle_aiming(delta: float) -> void:
	# Check if holding aim while a sniper rifle is active
	is_aiming = Input.is_action_pressed("aim") and is_sniper_equipped
	
	# Smoothly interpolate the Camera FOV
	var target_fov: float = sniper_zoom_fov if is_aiming else default_fov
	camera.fov = lerp(camera.fov, target_fov, zoom_speed * delta)
	
	# Toggle the 2D scope overlay and hide the 3D viewmodel once zoomed in
	var fully_scoped: bool = is_aiming and camera.fov <= (sniper_zoom_fov + 15.0)
	scope_overlay.visible = fully_scoped
	weapon_model.visible = not fully_scoped
