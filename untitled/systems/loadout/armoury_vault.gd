extends Node

signal vault_updated

var owned_weapons: Array[WeaponData] = []
var available_classes: Array[JavelinClassData] = []

func _ready() -> void:
	# Starter weapons so the Forge always has items to test
	for i in 4:
		owned_weapons.append(WeaponData.roll_random_weapon())

func add_weapon(weapon: WeaponData) -> void:
	if weapon != null and not (weapon in owned_weapons):
		owned_weapons.append(weapon)
		vault_updated.emit()
