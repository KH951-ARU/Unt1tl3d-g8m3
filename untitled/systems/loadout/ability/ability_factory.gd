class_name AbilityFactory
extends RefCounted

static func build_starter_abilities() -> Array[AbilityData]:
	return [
		# --- RANGER (Combo: IMPACT - heavy single-target detonation) ---
		_make("Inferno Grenade", JavelinClassData.Archetype.RANGER, AbilityData.GearSlotType.ASSAULT_LAUNCHER,
			140.0, HealthComponent.DamageType.FIRE, AbilityData.ComboTag.PRIMER, AbilityData.DeliveryShape.PROJECTILE, 5.0, 8.0, 1,
			"Ignites enemies in a fiery blast, priming them for combos."),
		_make("Frag Grenade", JavelinClassData.Archetype.RANGER, AbilityData.GearSlotType.ASSAULT_LAUNCHER,
			230.0, HealthComponent.DamageType.IMPACT, AbilityData.ComboTag.DETONATOR, AbilityData.DeliveryShape.PROJECTILE, 5.5, 7.0, 1,
			"High-explosive ordnance that triggers massive Impact combo damage."),
		_make("Pulse Blast", JavelinClassData.Archetype.RANGER, AbilityData.GearSlotType.STRIKE_SYSTEM,
			260.0, HealthComponent.DamageType.IMPACT, AbilityData.ComboTag.DETONATOR, AbilityData.DeliveryShape.BEAM_STRIKE, 1.5, 6.0, 1,
			"Fires a high-energy palm repulsor beam that strips shields and detonates combos."),
		_make("Venom Darts", JavelinClassData.Archetype.RANGER, AbilityData.GearSlotType.STRIKE_SYSTEM,
			120.0, HealthComponent.DamageType.ACID, AbilityData.ComboTag.PRIMER, AbilityData.DeliveryShape.PROJECTILE, 2.0, 5.5, 2,
			"Launches tracking acid darts that corrode armor and prime targets."),

		# --- COLOSSUS (Combo: BLAST - AoE explosion around detonated target) ---
		_make("Flamethrower", JavelinClassData.Archetype.COLOSSUS, AbilityData.GearSlotType.ASSAULT_LAUNCHER,
			160.0, HealthComponent.DamageType.FIRE, AbilityData.ComboTag.PRIMER, AbilityData.DeliveryShape.AREA_SLAM, 6.5, 7.5, 1,
			"Scorches everything in front of the Colossus, priming groups with Fire."),
		_make("High Explosive Mortar", JavelinClassData.Archetype.COLOSSUS, AbilityData.GearSlotType.ASSAULT_LAUNCHER,
			280.0, HealthComponent.DamageType.IMPACT, AbilityData.ComboTag.DETONATOR, AbilityData.DeliveryShape.PROJECTILE, 7.0, 9.0, 1,
			"Arcing shoulder mortar that triggers an AoE Blast combo detonation."),
		_make("Railgun", JavelinClassData.Archetype.COLOSSUS, AbilityData.GearSlotType.STRIKE_SYSTEM,
			320.0, HealthComponent.DamageType.IMPACT, AbilityData.ComboTag.DETONATOR, AbilityData.DeliveryShape.BEAM_STRIKE, 1.5, 6.5, 1,
			"Hyper-velocity kinetic slug with massive weak-point and armor damage."),
		_make("Shock Coil", JavelinClassData.Archetype.COLOSSUS, AbilityData.GearSlotType.STRIKE_SYSTEM,
			145.0, HealthComponent.DamageType.LIGHTNING, AbilityData.ComboTag.PRIMER, AbilityData.DeliveryShape.SELF_AURA, 7.5, 8.0, 1,
			"Discharges lightning arcs around your suit, priming nearby enemies."),

		# --- STORM (Combo: CHAINS - spreads elemental status to nearby enemies) ---
		_make("Ice Storm", JavelinClassData.Archetype.STORM, AbilityData.GearSlotType.ASSAULT_LAUNCHER,
			135.0, HealthComponent.DamageType.ICE, AbilityData.ComboTag.PRIMER, AbilityData.DeliveryShape.PROJECTILE, 6.0, 6.0, 3,
			"Conjures shards of ice that freeze and prime clustered foes."),
		_make("Lightning Strike", JavelinClassData.Archetype.STORM, AbilityData.GearSlotType.ASSAULT_LAUNCHER,
			240.0, HealthComponent.DamageType.LIGHTNING, AbilityData.ComboTag.DETONATOR, AbilityData.DeliveryShape.BEAM_STRIKE, 4.5, 7.5, 1,
			"Calls down a focused bolt that detonates and chains elemental effects."),
		_make("Burning Orb", JavelinClassData.Archetype.STORM, AbilityData.GearSlotType.STRIKE_SYSTEM,
			220.0, HealthComponent.DamageType.FIRE, AbilityData.ComboTag.DETONATOR, AbilityData.DeliveryShape.PROJECTILE, 4.0, 4.5, 3,
			"Hurls an explosive fireball that detonates primed enemies."),
		_make("Living Flame", JavelinClassData.Archetype.STORM, AbilityData.GearSlotType.STRIKE_SYSTEM,
			150.0, HealthComponent.DamageType.FIRE, AbilityData.ComboTag.PRIMER, AbilityData.DeliveryShape.PROJECTILE, 5.0, 8.5, 1,
			"Releases a seeking burst of flame that ignites and primes targets."),

		# --- INTERCEPTOR (Combo: AURA - grants an elemental melee aura to your suit) ---
		_make("Cryo Glaive", JavelinClassData.Archetype.INTERCEPTOR, AbilityData.GearSlotType.ASSAULT_LAUNCHER,
			130.0, HealthComponent.DamageType.ICE, AbilityData.ComboTag.PRIMER, AbilityData.DeliveryShape.PROJECTILE, 2.5, 6.0, 2,
			"Throws a seeking cryo blade that freezes and primes a target."),
		_make("Detonating Strike", JavelinClassData.Archetype.INTERCEPTOR, AbilityData.GearSlotType.ASSAULT_LAUNCHER,
			210.0, HealthComponent.DamageType.LIGHTNING, AbilityData.ComboTag.DETONATOR, AbilityData.DeliveryShape.AREA_SLAM, 4.5, 6.5, 1,
			"Charges an enemy with unstable energy that detonates for an Elemental Aura."),
		_make("Tempest Strike", JavelinClassData.Archetype.INTERCEPTOR, AbilityData.GearSlotType.STRIKE_SYSTEM,
			250.0, HealthComponent.DamageType.IMPACT, AbilityData.ComboTag.DETONATOR, AbilityData.DeliveryShape.AREA_SLAM, 3.5, 5.5, 1,
			"Devastating spinning kick that staggers and detonates primed targets."),
		_make("Acid Bomb", JavelinClassData.Archetype.INTERCEPTOR, AbilityData.GearSlotType.STRIKE_SYSTEM,
			140.0, HealthComponent.DamageType.ACID, AbilityData.ComboTag.PRIMER, AbilityData.DeliveryShape.PROJECTILE, 5.5, 7.0, 1,
			"Shatters a flask of corrosive acid, reducing enemy armor and priming them.")
	]

static func _make(
	p_name: String, arch: JavelinClassData.Archetype, slot: AbilityData.GearSlotType,
	dmg: float, elem: HealthComponent.DamageType, combo: AbilityData.ComboTag,
	shape: AbilityData.DeliveryShape, radius: float, cd: float, charges: int, desc: String
) -> AbilityData:
	var a := AbilityData.new()
	a.ability_name = p_name
	a.allowed_archetype = arch
	a.slot_type = slot
	a.base_damage = dmg
	a.damage_type = elem
	a.combo_tag = combo
	a.delivery_shape = shape
	a.blast_radius = radius
	a.cooldown = cd
	a.max_charges = charges
	a.description = desc
	a.rarity = WeaponData.Rarity.RARE
	a.power_level = 35
	return a
