class_name JavelinClassData
extends Resource

enum Archetype {RANGER, COLOSSUS, STORM,INTERCEPTOR }
enum ComboBonus {IMPACT, BLAST, CHAINS, AURA}

@export var class_name_str: String = "Ranger"
@export var archetype: Archetype = Archetype.RANGER
@export var combo_bonus: ComboBonus = ComboBonus.IMPACT

@export_group("Health & Defense")
@export var max_armor: float = 1000.0
@export var max_shield: float = 500.0
@export var shield_regen_rate: float = 120.0
@export var shield_regen_delay: float = 3.5

@export_group("Mobility Overrides")
@export var walk_speed: float = 8.0
@export var flight_speed: float = 24.0
@export var hover_heat_multiplier: float = 1.0
@export var max_jumps: int = 1 
