class_name AbilityData
extends Resource

enum GearSlotType {
	ASSAULT_LAUNCHER, # Slot Q (e.g., Grenades, Ordnance, Focus Seals, Strike Systems)
	STRIKE_SYSTEM     # Slot E (e.g., Wrist Launchers, Heavy Assault, Blast Seals, Assault Systems)
}

enum ComboTag { NONE, PRIMER, DETONATOR }
enum DeliveryShape { PROJECTILE, AREA_SLAM, BEAM_STRIKE, SELF_AURA }

@export var ability_name: String = "Frag Grenade"
@export var rarity: WeaponData.Rarity = WeaponData.Rarity.COMMON
@export var power_level: int = 15
@export var allowed_archetype: JavelinClassData.Archetype = JavelinClassData.Archetype.RANGER
@export var slot_type: GearSlotType = GearSlotType.ASSAULT_LAUNCHER

@export_group("Combat & Combo Stats")
@export var base_damage: float = 180.0
@export var damage_type: HealthComponent.DamageType = HealthComponent.DamageType.IMPACT
@export var combo_tag: ComboTag = ComboTag.DETONATOR
@export var delivery_shape: DeliveryShape = DeliveryShape.PROJECTILE
@export var blast_radius: float = 4.5
@export var cooldown: float = 7.0
@export var max_charges: int = 1
@export var additive_damage_bonus: float = 0.0
@export_multiline var description: String = "High-explosive grenade that detonates primed targets."

func can_equip(archetype: JavelinClassData.Archetype, target_slot: int) -> bool:
	return archetype == allowed_archetype and int(slot_type) == target_slot

func get_effective_damage() -> float:
	var tier_mult := 1.0 + (int(rarity) * 0.35)
	return base_damage * tier_mult * (1.0 + additive_damage_bonus)

func get_combo_label() -> String:
	match combo_tag:
		ComboTag.PRIMER: return "[PRIMER]"
		ComboTag.DETONATOR: return "[DETONATOR]"
	return ""
