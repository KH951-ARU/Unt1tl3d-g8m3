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

enum FireMode { AUTO, SEMI_AUTO, BURST }
enum AntiHealthTag { NONE, SHIELD_BREAKER, ARMOR_BUSTER }

@export var weapon_name: String = "Defender Assault Rifle"
@export var category: WeaponCategory = WeaponCategory.ASSAULT_RIFLE
@export var fire_mode: FireMode = FireMode.AUTO

@export_group("Ballistics & Ammo")
@export var base_damage: float = 45.0
@export var fire_rate: float = 9.0          # Rounds per second
@export var magazine_size: int = 32
@export var max_reserve_ammo: int = 256
@export var reload_time: float = 1.6
@export var pellets_per_shot: int = 1       # >1 for Shotguns
@export var spread_degrees: float = 1.2
@export var max_range: float = 120.0
@export var crit_multiplier: float = 1.5

@export_group("Anthem Combat Tags")
@export var damage_type: HealthComponent.DamageType = HealthComponent.DamageType.IMPACT
@export var anti_health_tag: AntiHealthTag = AntiHealthTag.NONE
@export var is_blast: bool = false
@export var additive_damage_bonus: float = 0.0 # e.g. 0.50 for +50% Weapon Dmg inscription

@export_group("Aim Down Sights (ADS)")
@export var ads_fov: float = 55.0              # Default hip-fire is usually 75.0
@export var ads_spread_multiplier: float = 0.35 # Tightens bullet spread to 35% while aiming
@export var ads_recoil_multiplier: float = 0.65 # Reduces camera kick while aiming

@export_group("Class Restrictions")
@export var allowed_archetypes: Array[JavelinClassData.Archetype] = [
	JavelinClassData.Archetype.RANGER,
	JavelinClassData.Archetype.COLOSSUS,
	JavelinClassData.Archetype.STORM,
	JavelinClassData.Archetype.INTERCEPTOR
]

func can_equip(archetype: JavelinClassData.Archetype) -> bool:
	return archetype in allowed_archetypes

func calculate_shot_damage(is_crit: bool = false) -> float:
	var dmg: float = base_damage * (1.0 + additive_damage_bonus)
	if is_crit:
		dmg *= crit_multiplier
	return dmg
