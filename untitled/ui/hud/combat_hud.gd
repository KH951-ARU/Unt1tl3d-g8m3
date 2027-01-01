class_name CombatHUD
extends CanvasLayer

@export var player_path: NodePath

@onready var hit_marker: Label = find_child("HitMarker", true, false)
@onready var class_label: Label = find_child("ClassLabel", true, false)
@onready var shield_bar: ProgressBar = find_child("ShieldBar", true, false)
@onready var armor_bar: ProgressBar = find_child("ArmorBar", true, false)
@onready var state_label: Label = find_child("StateLabel", true, false)
@onready var heat_bar: ProgressBar = find_child("HeatBar", true, false)
@onready var weapon_name_label: Label = find_child("WeaponNameLabel", true, false)
@onready var ammo_label: Label = find_child("AmmoLabel", true, false)
@onready var loot_banner: PanelContainer = find_child("LootBanner", true, false)
@onready var loot_header_label: Label = find_child("LootHeaderLabel", true, false)
@onready var loot_name_label: Label = find_child("LootNameLabel", true, false)
@onready var loot_perk_label: Label = find_child("LootPerkLabel", true, false)

var _player: Node
var _health: HealthComponent
var _weapons: WeaponManager
var _hit_marker_timer: float = 0.0
var _loot_tween: Tween

func _ready() -> void:
	if loot_banner != null:
		loot_banner.visible = false
	if hit_marker != null:
		hit_marker.visible = false
	_bind_player()

func _bind_player() -> void:
	if not player_path.is_empty():
		_player = get_node_or_null(player_path)
	if _player == null and get_parent() is CharacterBody3D:
		_player = get_parent()
	if _player == null:
		_player = get_tree().get_first_node_in_group("player")
	if _player == null:
		push_warning("CombatHUD: Could not find Javelin player node.")
		return

	if class_label != null and "class_data" in _player and _player.class_data != null:
		class_label.text = "JAVELIN: %s" % _player.class_data.class_name_str.to_upper()

	_health = _player.get_node_or_null("HealthComponent")
	if _health != null:
		_health.health_changed.connect(_on_health_changed)
		_on_health_changed(_health.current_armor, _health.max_armor, _health.current_shield, _health.max_shield)

	_weapons = _player.get_node_or_null("WeaponManager")
	if _weapons != null:
		_weapons.weapon_switched.connect(_on_weapon_switched)
		_weapons.ammo_changed.connect(_on_ammo_changed)
		_weapons.reload_started.connect(_on_reload_started)
		_weapons.hit_confirmed.connect(_on_hit_confirmed)
		_weapons.weapon_looted.connect(_on_weapon_looted)

		var active_gun: WeaponData = _weapons.get_active_weapon()
		if active_gun != null:
			_on_weapon_switched(_weapons.active_slot, active_gun)
			_on_ammo_changed(_weapons._mag_ammo[_weapons.active_slot], _weapons._reserve_ammo[_weapons.active_slot])

func _process(delta: float) -> void:
	if _hit_marker_timer > 0.0:
		_hit_marker_timer -= delta
		if _hit_marker_timer <= 0.0 and hit_marker != null:
			hit_marker.visible = false

	if _player == null:
		return

	if heat_bar != null and "max_heat" in _player and "heat" in _player:
		heat_bar.max_value = _player.max_heat
		heat_bar.value = _player.heat

	if state_label != null:
		if "overheated" in _player and _player.overheated:
			state_label.text = "OVERHEATED!"
			state_label.modulate = Color(1.0, 0.25, 0.25)
		elif "state" in _player:
			var state_names := ["GROUND", "FLIGHT", "HOVER"]
			var idx: int = clamp(_player.state, 0, state_names.size() - 1)
			state_label.text = state_names[idx]
			state_label.modulate = Color(0.4, 0.9, 1.0) if idx > 0 else Color(0.9, 0.9, 0.9)

func _on_health_changed(cur_armor: float, m_armor: float, cur_shield: float, m_shield: float) -> void:
	if shield_bar != null:
		shield_bar.visible = m_shield > 0.0
		shield_bar.max_value = max(m_shield, 1.0)
		shield_bar.value = cur_shield

	if armor_bar != null:
		armor_bar.max_value = max(m_armor, 1.0)
		armor_bar.value = cur_armor

func _on_weapon_switched(slot_index: int, weapon: WeaponData) -> void:
	if weapon_name_label == null:
		return
	if weapon == null:
		weapon_name_label.text = "[%d] EMPTY" % (slot_index + 1)
		weapon_name_label.modulate = Color.WHITE
		if ammo_label != null:
			ammo_label.text = "-- / --"
	else:
		weapon_name_label.text = "[%d] %s (PWR %d)" % [
			slot_index + 1,
			weapon.weapon_name.to_upper(),
			weapon.power_level
		]
		weapon_name_label.modulate = weapon.get_rarity_color()

func _on_ammo_changed(current_mag: int, reserve_ammo: int) -> void:
	if ammo_label == null:
		return
	ammo_label.text = "%d / %d" % [current_mag, reserve_ammo]
	ammo_label.modulate = Color(1.0, 0.35, 0.35) if current_mag == 0 else Color.WHITE

func _on_reload_started(_duration: float) -> void:
	if ammo_label == null:
		return
	ammo_label.text = "RELOADING..."
	ammo_label.modulate = Color(1.0, 0.85, 0.3)

func _on_hit_confirmed(_target: Node, _damage: float, is_crit: bool) -> void:
	if hit_marker == null:
		return
	hit_marker.visible = true
	hit_marker.text = "CRIT!" if is_crit else "×"
	hit_marker.modulate = Color(1.0, 0.85, 0.1) if is_crit else Color.WHITE
	_hit_marker_timer = 0.14

func _on_weapon_looted(weapon: WeaponData) -> void:
	if loot_banner == null or weapon == null:
		return

	var rarity_color: Color = weapon.get_rarity_color()

	if loot_header_label != null:
		loot_header_label.text = "%s  •  POWER %d" % [
			weapon.get_rarity_name().to_upper(),
			weapon.power_level
		]
		loot_header_label.modulate = rarity_color

	if loot_name_label != null:
		loot_name_label.text = weapon.weapon_name.to_upper()
		loot_name_label.modulate = rarity_color

	if loot_perk_label != null:
		var bonus_pct := int(round(weapon.additive_damage_bonus * 100.0))
		var lines: Array[String] = []
		if bonus_pct > 0:
			lines.append("+%d%% Weapon Damage" % bonus_pct)
		if not weapon.special_perk_description.is_empty():
			lines.append("◆ %s" % weapon.special_perk_description)

		loot_perk_label.visible = not lines.is_empty()
		loot_perk_label.text = "\n".join(lines)

	# Tint the panel's left border to match the engram rarity
	var style := loot_banner.get_theme_stylebox("panel")
	if style is StyleBoxFlat:
		var custom_style: StyleBoxFlat = style.duplicate()
		custom_style.border_color = rarity_color
		loot_banner.add_theme_stylebox_override("panel", custom_style)

	# Cancel any active banner animation and slide/fade in cleanly
	if _loot_tween != null and _loot_tween.is_valid():
		_loot_tween.kill()

	loot_banner.visible = true
	loot_banner.modulate.a = 0.0

	_loot_tween = create_tween()
	_loot_tween.tween_property(loot_banner, "modulate:a", 1.0, 0.2)
	_loot_tween.tween_interval(3.5)
	_loot_tween.tween_property(loot_banner, "modulate:a", 0.0, 0.4)
	_loot_tween.tween_callback(func(): loot_banner.visible = false)
