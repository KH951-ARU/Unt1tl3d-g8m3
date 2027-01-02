class_name ForgeMenu
extends Control

@export var class_presets: Array[JavelinClassData] = [] # Drag ranger.tres, colossus.tres, storm.tres, interceptor.tres here

@onready var class_selector: OptionButton = find_child("ClassSelector", true, false)
@onready var stats_label: RichTextLabel = find_child("StatsLabel", true, false)
@onready var primary_btn: Button = find_child("PrimarySlotBtn", true, false)
@onready var secondary_btn: Button = find_child("SecondarySlotBtn", true, false)
@onready var vault_list: VBoxContainer = find_child("VaultList", true, false)
@onready var inspector_label: RichTextLabel = find_child("InspectorLabel", true, false)


var _player: Node3D
var _weapons: WeaponManager
var _selected_slot: int = 0
var _is_rotating_suit: bool = false

func _ready() -> void:
	visible = false
	if primary_btn != null:
		primary_btn.pressed.connect(func(): _select_slot(0))
	if secondary_btn != null:
		secondary_btn.pressed.connect(func(): _select_slot(1))
	if class_selector != null:
		class_selector.item_selected.connect(_on_class_selected)
	ArmouryVault.vault_updated.connect(_refresh_vault)

	for preset in class_presets:
		if preset != null:
			class_selector.add_item(preset.class_name_str)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_forge") or (event is InputEventKey and event.pressed and event.keycode == KEY_F):
		toggle_forge()
		get_viewport().set_input_as_handled()

	if not visible:
		return

	# Allow dragging in the open centre area to spin the 3D Javelin
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_is_rotating_suit = event.pressed
	elif event is InputEventMouseMotion and _is_rotating_suit and _player != null:
		_player.rotate_y(event.relative.x * 0.01)

func toggle_forge() -> void:
	visible = not visible
	if visible:
		_bind_local_player()
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		_refresh_all()
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _bind_local_player() -> void:
	for p in get_tree().get_nodes_in_group("player"):
		if p.is_multiplayer_authority():
			_player = p
			_weapons = p.get_node_or_null("WeaponManager")
			break

func _select_slot(slot: int) -> void:
	_selected_slot = slot
	_refresh_slots()
	_refresh_vault()

func _on_class_selected(index: int) -> void:
	if _player == null or index < 0 or index >= class_presets.size():
		return
	var data := class_presets[index]
	if _player.has_method("apply_class_data"):
		_player.apply_class_data(data)
	_refresh_all()

func _refresh_all() -> void:
	_refresh_stats()
	_refresh_slots()
	_refresh_vault()

func _refresh_stats() -> void:
	if _player == null or stats_label == null:
		return
	var data: JavelinClassData = _player.get("class_data")
	if data == null:
		return

	var total_power: int = 0
	if _weapons != null:
		for s in 2:
			var w: WeaponData = _weapons._slots[s]
			if w != null:
				total_power += w.power_level

	var combo_name: String = JavelinClassData.ComboBonus.keys()[data.combo_bonus]
	stats_label.text = (
		"[color=#3CE8FF]TOTAL POWER:[/color] %d\n" +
		"[color=#FFB82E]ARMOUR:[/color] %d   [color=#3CE8FF]SHIELD:[/color] %d\n" +
		"[color=#3CE8FF]FLIGHT SPEED:[/color] %.0f m/s\n" +
		"[color=#3CE8FF]COMBO EFFECT:[/color] %s"
	) % [total_power, int(data.max_armor), int(data.max_shield), data.flight_speed, combo_name]

func _refresh_slots() -> void:
	if _weapons == null:
		return
	_style_slot_button(primary_btn, 0, _weapons._slots[0])
	_style_slot_button(secondary_btn, 1, _weapons._slots[1])

func _style_slot_button(btn: Button, slot: int, weapon: WeaponData) -> void:
	var prefix := "▶ " if _selected_slot == slot else "   "
	if weapon == null:
		btn.text = "%sSLOT %d: [EMPTY]" % [prefix, slot + 1]
		btn.modulate = Color(0.7, 0.7, 0.7)
	else:
		btn.text = "%sSLOT %d: %s [PWR %d]" % [prefix, slot + 1, weapon.weapon_name.to_upper(), weapon.power_level]
		btn.modulate = weapon.get_rarity_color()

func _refresh_vault() -> void:
	for child in vault_list.get_children():
		child.queue_free()

	var current_arch: int = -1
	if _player != null and _player.get("class_data") != null:
		current_arch = _player.class_data.archetype

	for weapon in ArmouryVault.owned_weapons:
		var btn := Button.new()
		var allowed := (current_arch == -1) or weapon.can_equip(current_arch as JavelinClassData.Archetype)
		btn.text = "[%s | PWR %d] %s" % [weapon.get_rarity_name().to_upper(), weapon.power_level, weapon.weapon_name]
		btn.modulate = weapon.get_rarity_color() if allowed else Color(0.45, 0.45, 0.45)
		btn.disabled = not allowed
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT

		btn.mouse_entered.connect(func(): _inspect_weapon(weapon))
		btn.pressed.connect(func():
			if _weapons != null:
				_weapons.equip_weapon(_selected_slot, weapon, current_arch)
				_refresh_all()
		)
		vault_list.add_child(btn)

func _inspect_weapon(weapon: WeaponData) -> void:
	if inspector_label == null or weapon == null:
		return
	var hex := weapon.get_rarity_color().to_html(false)
	var bonus_pct := int(round(weapon.additive_damage_bonus * 100.0))
	var perk_text := ("\n[color=#FF8822]◆ %s[/color]" % weapon.special_perk_description) if not weapon.special_perk_description.is_empty() else ""

	inspector_label.text = (
		"[color=#%s][b]%s[/b] (%s • PWR %d)[/color]\n" +
		"Damage: %.0f  |  RPM: %.0f  |  Mag: %d\n" +
		"Inscription: +%d%% Weapon Damage%s"
	) % [
		hex,
		weapon.weapon_name,
		weapon.get_rarity_name(),
		weapon.power_level,
		weapon.base_damage * weapon.get_tier_multiplier(),
		weapon.fire_rate * 60.0,
		weapon.magazine_size,
		bonus_pct,
		perk_text
	]
