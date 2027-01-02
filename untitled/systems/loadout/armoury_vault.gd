extends Node

signal vault_updated

var owned_weapons: Array[WeaponData] = []
var available_classes: Array[JavelinClassData] = []

var owned_abilities: Array[AbilityData] = []

func _ready() -> void:
	for i in 4:
		owned_weapons.append(WeaponData.roll_random_weapon())
	owned_abilities = AbilityFactory.build_starter_abilities()

func add_weapon(weapon: WeaponData) -> void:
	if weapon != null and not (weapon in owned_weapons):
		owned_weapons.append(weapon)
		vault_updated.emit()
