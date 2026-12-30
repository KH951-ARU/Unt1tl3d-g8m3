class_name WeaponData
extends Resource

enum WeaponCategory {
	ASSAULT_RIFLE,
	LMG,
	MARKSMAN_RIFLE,
	SHOTGUN,
	SNIPER_RIFLE,
	AUTOCANNON,       # Colossus only
	GRENADE_LAUNCHER, # Colossus only
	HEAVY_PISTOL,     # Ranger, Storm, Interceptor only
	MACHINE_PISTOL,   # Ranger, Storm, Interceptor only
	BLADE_SLINGER,
	PULSE_ACCELERATOR,
	VOLT_CASTER
}

enum Rarity {
	COMMON,      # White  (Tier 1)
	UNCOMMON,    # Green  (Tier 2)
	RARE,        # Blue   (Tier 3)
	EPIC,        # Purple (Tier 4)
	MASTERWORK,  # Orange (Tier 5 - unlocks unique perk)
	LEGENDARY    # Gold   (Tier 6 - max power & perk)
}

enum FireMode { AUTO, SEMI_AUTO, BURST }
enum AntiHealthTag { NONE, SHIELD_BREAKER, ARMOR_BUSTER }

@export var weapon_name: String = "Defender Assault Rifle"
@export var rarity: Rarity = Rarity.COMMON
@export var power_level: int = 1
@export var category: WeaponCategory = WeaponCategory.ASSAULT_RIFLE
@export var fire_mode: FireMode = FireMode.AUTO

@export_group("Ballistics & Ammo")
@export var base_damage: float = 45.0
@export var fire_rate: float = 9.0
@export var magazine_size: int = 32
@export var max_reserve_ammo: int = 256
@export var reload_time: float = 1.6
@export var pellets_per_shot: int = 1
@export var spread_degrees: float = 1.2
@export var max_range: float = 120.0
@export var crit_multiplier: float = 1.5

@export_group("Aim Down Sights (ADS)")
@export var ads_fov: float = 55.0
@export var ads_spread_multiplier: float = 0.35
@export var ads_recoil_multiplier: float = 0.65

@export_group("Anthem Combat Tags & Rarity")
@export var damage_type: HealthComponent.DamageType = HealthComponent.DamageType.IMPACT
@export var anti_health_tag: AntiHealthTag = AntiHealthTag.NONE
@export var is_blast: bool = false
@export var additive_damage_bonus: float = 0.0 # Sum of weapon damage inscriptions (e.g., 1.50 = +150%)
@export_multiline var special_perk_description: String = "" # Masterwork / Legendary passive

@export_group("Class Restrictions")
@export var allowed_archetypes: Array[JavelinClassData.Archetype] = [
	JavelinClassData.Archetype.RANGER,
	JavelinClassData.Archetype.COLOSSUS,
	JavelinClassData.Archetype.STORM,
	JavelinClassData.Archetype.INTERCEPTOR
]

func can_equip(archetype: JavelinClassData.Archetype) -> bool:
	return archetype in allowed_archetypes

func get_rarity_color() -> Color:
	match rarity:
		Rarity.COMMON: return Color(0.85, 0.85, 0.85)     # White
		Rarity.UNCOMMON: return Color(0.30, 0.85, 0.40)   # Green
		Rarity.RARE: return Color(0.25, 0.65, 1.00)       # Blue
		Rarity.EPIC: return Color(0.72, 0.35, 1.00)       # Purple
		Rarity.MASTERWORK: return Color(1.00, 0.48, 0.12) # Orange
		Rarity.LEGENDARY: return Color(1.00, 0.85, 0.15)  # Gold
	return Color.WHITE

func get_rarity_name() -> String:
	return Rarity.keys()[rarity].capitalize()

func get_tier_multiplier() -> float:
	# Scales base weapon power cleanly across rarities
	match rarity:
		Rarity.COMMON: return 1.0
		Rarity.UNCOMMON: return 1.25
		Rarity.RARE: return 1.6
		Rarity.EPIC: return 2.1
		Rarity.MASTERWORK: return 2.9
		Rarity.LEGENDARY: return 3.8
	return 1.0

func calculate_shot_damage(is_crit: bool = false) -> float:
	var scaled_base: float = base_damage * get_tier_multiplier()
	var dmg: float = scaled_base * (1.0 + additive_damage_bonus)
	if is_crit:
		dmg *= crit_multiplier
	return dmg
