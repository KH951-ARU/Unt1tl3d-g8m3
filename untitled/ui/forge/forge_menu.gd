class_name ForgeMenu
extends Control

@export var class_presets: Array[JavelinClassData] = [] # Drag ranger.tres, colossus.tres, storm.tres, interceptor.tres here

@onready var class_selector: OptionButton = find_child("ClassSelector", true, false)
@onready var stats_label: RichTextLabel = find_child("StatsLabel", true, false)
@onready var primary_btn: Button = find_child("PrimarySlotBtn", true, false)
@onready var secondary_btn: Button = find_child("SecondarySlotBtn", true, false)
@onready var gear_q_btn: Button = find_child("GearQSlotBtn", true, false)
@onready var gear_e_btn: Button = find_child("GearESlotBtn", true, false)
@onready var vault_list: VBoxContainer = find_child("VaultList", true, false)
@onready var inspector_label: RichTextLabel = find_child("InspectorLabel", true, false)

const SLOT_LABELS: Array[String] = ["PRIMARY", "SECONDARY", "GEAR [Q]", "GEAR [E]"]

var _player: Node3D
var _weapons: WeaponManager
var _abilities: AbilityManager
var _selected_slot: int = 0
var _is_rotating_suit: bool = false


func _ready() -> void:
	visible = false
	_ensure_gear_slot_buttons()

	var slot_buttons: Array[Button] = [primary_btn, secondary_btn, gear_q_btn, gear_e_btn]
	for i in slot_buttons.size():
		if slot_buttons[i] != null:
			slot_buttons[i].pressed.connect(_select_slot.bind(i))

	if class_selector != null:
		class_selector.item_selected.connect(_on_class_selected)
	ArmouryVault.vault_updated.connect(_refresh_vault)

	for preset in class_presets:
		if preset != null:
			class_selector.add_item(preset.class_name_str)


func _ensure_gear_slot_buttons() -> void:
	if secondary_btn == null or secondary_btn.get_parent() == null:
		return
	var container := secondary_btn.get_parent()
	var insert_idx := secondary_btn.get_index() + 1

	if gear_q_btn == null:
		gear_q_btn = Button.new()
		gear_q_btn.name = "GearQSlotBtn"
		gear_q_btn.alignment = secondary_btn.alignment
		container.add_child(gear_q_btn)
		container.move_child(gear_q_btn, insert_idx)
		insert_idx += 1

	if gear_e_btn == null:
		gear_e_btn = Button.new()
		gear_e_btn.name = "GearESlotBtn"
		gear_e_btn.alignment = secondary_btn.alignment
		container.add_child(gear_e_btn)
		container.move_child(gear_e_btn, insert_idx)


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
			_abilities = p.get_node_or_null("AbilityManager")
			break


func _select_slot(slot: int) -> void:
	_selected_slot = clampi(slot, 0, 3)
	_refresh_slots()
	_refresh_vault()


func _on_class_selected(index: int) -> void:
	if _player == null or index < 0 or index >= class_presets.size():
		return
	var data := class_presets[index]
	if _player.has_method("apply_class_data"):
		_player.apply_class_data(data)
	if _abilities != null:
		_abilities.auto_equip_defaults_for_class(data.archetype)
	_refresh_all()


func _refresh_all() -> void:
	_refresh_stats()
	_refresh_slots()
	_refresh_vault()


func _get_equipped_in_slot(slot: int) -> Resource:
	match slot:
		0, 1:
			if _weapons != null and slot < _weapons._slots.size():
				return _weapons._slots[slot]
		2, 3:
			var gear_idx: int = slot - 2
			if _abilities != null and gear_idx < _abilities.slots.size():
				return _abilities.slots[gear_idx]
	return null


func _refresh_stats() -> void:
	if _player == null or stats_label == null:
		return
	var data: JavelinClassData = _player.get("class_data")
	if data == null:
		return

	var total_power: int = 0
	for s in 4:
		var item: Resource = _get_equipped_in_slot(s)
		if item is WeaponData:
			total_power += item.power_level
		elif item is AbilityData:
			total_power += item.power_level

	var combo_name: String = JavelinClassData.ComboBonus.keys()[data.combo_bonus]
	stats_label.text = (
		"[color=#3CE8FF]TOTAL POWER:[/color] %d\n" +
		"[color=#FFB82E]ARMOUR:[/color] %d   [color=#3CE8FF]SHIELD:[/color] %d\n" +
		"[color=#3CE8FF]FLIGHT SPEED:[/color] %.0f m/s\n" +
		"[color=#3CE8FF]COMBO EFFECT:[/color] %s"
	) % [total_power, int(data.max_armor), int(data.max_shield), data.flight_speed, combo_name]


func _refresh_slots() -> void:
	var slot_buttons: Array[Button] = [primary_btn, secondary_btn, gear_q_btn, gear_e_btn]
	for s in 4:
		if slot_buttons[s] != null:
			_style_slot_button(slot_buttons[s], s, _get_equipped_in_slot(s))


func _style_slot_button(btn: Button, slot: int, item: Resource) -> void:
	var prefix: String = "▶ " if _selected_slot == slot else "   "
	var label_name: String = SLOT_LABELS[slot]

	if item == null:
		btn.text = "%s%s: [EMPTY]" % [prefix, label_name]
		btn.modulate = Color(0.7, 0.7, 0.7)
	elif item is WeaponData:
		btn.text = "%s%s: %s [PWR %d]" % [prefix, label_name, item.weapon_name.to_upper(), item.power_level]
		btn.modulate = item.get_rarity_color()
	elif item is AbilityData:
		btn.text = "%s%s: %s [PWR %d]" % [prefix, label_name, item.ability_name.to_upper(), item.power_level]
		btn.modulate = _get_rarity_color(item.rarity)


func _refresh_vault() -> void:
	if vault_list == null:
		return
	for child in vault_list.get_children():
		child.queue_free()

	var current_arch: int = -1
	if _player != null and _player.get("class_data") != null:
		current_arch = _player.class_data.archetype

	if _selected_slot <= 1:
		# Slots 0 & 1: Primary & Secondary Weapons
		for weapon: WeaponData in ArmouryVault.owned_weapons:
			var btn := Button.new()
			var allowed: bool = (current_arch == -1) or weapon.can_equip(current_arch as JavelinClassData.Archetype)
			btn.text = "[%s | PWR %d] %s" % [weapon.get_rarity_name().to_upper(), weapon.power_level, weapon.weapon_name]
			btn.modulate = weapon.get_rarity_color() if allowed else Color(0.45, 0.45, 0.45)
			btn.disabled = not allowed
			btn.alignment = HORIZONTAL_ALIGNMENT_LEFT

			btn.mouse_entered.connect(func(): _inspect_item(weapon))
			btn.pressed.connect(func():
				if _weapons != null:
					_weapons.equip_weapon(_selected_slot, weapon, current_arch)
					_refresh_all()
			)
			vault_list.add_child(btn)
	else:
		# Slots 2 & 3: Gear Q (slot 0 / ASSAULT_LAUNCHER) & Gear E (slot 1 / STRIKE_SYSTEM)
		var gear_idx: int = _selected_slot - 2
		for ability: AbilityData in ArmouryVault.owned_abilities:
			if ability == null:
				continue

			# Only display abilities matching the selected Gear slot (Q = 0, E = 1)
			if int(ability.slot_type) != gear_idx:
				continue

			var btn := Button.new()
			var allowed: bool = (current_arch == -1) or ability.can_equip(current_arch as JavelinClassData.Archetype, gear_idx)
			var rarity_str: String = WeaponData.Rarity.keys()[ability.rarity]
			var combo_tag: String = (" %s" % ability.get_combo_label()) if not ability.get_combo_label().is_empty() else ""

			btn.text = "[%s | PWR %d] %s%s" % [rarity_str, ability.power_level, ability.ability_name, combo_tag]
			btn.modulate = _get_rarity_color(ability.rarity) if allowed else Color(0.45, 0.45, 0.45)
			btn.disabled = not allowed
			btn.alignment = HORIZONTAL_ALIGNMENT_LEFT

			btn.mouse_entered.connect(func(): _inspect_item(ability))
			btn.pressed.connect(func():
				if _abilities != null and current_arch != -1:
					if _abilities.equip_ability(gear_idx, ability, current_arch as JavelinClassData.Archetype):
						_refresh_all()
			)
			vault_list.add_child(btn)


func _inspect_item(item: Resource) -> void:
	if inspector_label == null or item == null:
		return

	if item is WeaponData:
		var hex: String = item.get_rarity_color().to_html(false)
		var bonus_pct: int = int(round(item.additive_damage_bonus * 100.0))
		var perk_text: String = ("\n[color=#FF8822]◆ %s[/color]" % item.special_perk_description) if not item.special_perk_description.is_empty() else ""

		inspector_label.text = (
			"[color=#%s][b]%s[/b] (%s • PWR %d)[/color]\n" +
			"Damage: %.0f  |  RPM: %.0f  |  Mag: %d\n" +
			"Inscription: +%d%% Weapon Damage%s"
		) % [
			hex,
			item.weapon_name,
			item.get_rarity_name(),
			item.power_level,
			item.base_damage * item.get_tier_multiplier(),
			item.fire_rate * 60.0,
			item.magazine_size,
			bonus_pct,
			perk_text
		]
	elif item is AbilityData:
		var hex: String = _get_rarity_color(item.rarity).to_html(false)
		var rarity_name: String = WeaponData.Rarity.keys()[item.rarity].capitalize()
		var combo_str: String = ("  [color=#FFB82E]%s[/color]" % item.get_combo_label()) if not item.get_combo_label().is_empty() else ""
		var bonus_pct: int = int(round(item.additive_damage_bonus * 100.0))
		var inscription_line: String = ("\nInscription: +%d%% Gear Damage" % bonus_pct) if bonus_pct > 0 else ""

		inspector_label.text = (
			"[color=#%s][b]%s[/b] (%s • PWR %d)[/color]%s\n" +
			"Damage: %.0f  |  Cooldown: %.1fs  |  Charges: %d\n" +
			"%s%s"
		) % [
			hex,
			item.ability_name,
			rarity_name,
			item.power_level,
			combo_str,
			item.get_effective_damage(),
			item.cooldown,
			item.max_charges,
			item.description,
			inscription_line
		]


func _get_rarity_color(rarity: WeaponData.Rarity) -> Color:
	match rarity:
		WeaponData.Rarity.COMMON: return Color(0.85, 0.85, 0.85)
		WeaponData.Rarity.UNCOMMON: return Color(0.30, 0.85, 0.40)
		WeaponData.Rarity.RARE: return Color(0.24, 0.65, 1.00)
		WeaponData.Rarity.EPIC: return Color(0.72, 0.35, 1.00)
		WeaponData.Rarity.MASTERWORK: return Color(1.00, 0.55, 0.12)
		WeaponData.Rarity.LEGENDARY: return Color(1.00, 0.84, 0.15)
	return Color.WHITE
