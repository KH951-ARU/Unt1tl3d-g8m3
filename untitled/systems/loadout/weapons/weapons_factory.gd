class_name WeaponFactory
extends RefCounted

static func roll_weapon_variant(base_template: WeaponData, target_rarity: WeaponData.Rarity) -> WeaponData:
	# Duplicate the base .tres so we never overwrite the asset on disk
	var rolled: WeaponData = base_template.duplicate(true)
	rolled.rarity = target_rarity

	# Roll power level and additive inscription bonus by rarity tier
	match target_rarity:
		WeaponData.Rarity.COMMON:
			rolled.power_level = randi_range(1, 10)
			rolled.additive_damage_bonus = 0.0
		WeaponData.Rarity.UNCOMMON:
			rolled.power_level = randi_range(11, 20)
			rolled.additive_damage_bonus = snappedf(randf_range(0.05, 0.15), 0.01)
		WeaponData.Rarity.RARE:
			rolled.power_level = randi_range(21, 30)
			rolled.additive_damage_bonus = snappedf(randf_range(0.15, 0.35), 0.01)
		WeaponData.Rarity.EPIC:
			rolled.power_level = randi_range(31, 38)
			rolled.additive_damage_bonus = snappedf(randf_range(0.35, 0.75), 0.01)
		WeaponData.Rarity.MASTERWORK:
			rolled.power_level = 61
			rolled.additive_damage_bonus = snappedf(randf_range(0.75, 1.50), 0.01)
		WeaponData.Rarity.LEGENDARY:
			rolled.power_level = 80
			rolled.additive_damage_bonus = snappedf(randf_range(1.50, 2.50), 0.01)

	# Upgrade generic name with rarity prefix for non-unique tiers
	if target_rarity < WeaponData.Rarity.MASTERWORK:
		rolled.weapon_name = "%s %s" % [rolled.get_rarity_name(), base_template.weapon_name]

	return rolled
