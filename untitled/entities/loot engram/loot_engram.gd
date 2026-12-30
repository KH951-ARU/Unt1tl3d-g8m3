class_name LootEngram
extends RigidBody3D

@export var weapon_data: WeaponData
@export var pop_force: float = 6.0

@onready var engram_mesh: MeshInstance3D = $EngramMesh
@onready var beam_anchor: Node3D = $BeamAnchor
@onready var rarity_beam: MeshInstance3D = $BeamAnchor/RarityBeam
@onready var floor_light: OmniLight3D = $BeamAnchor/OmniLight3D
@onready var pickup_area: Area3D = $PickupArea

func _ready() -> void:
	if weapon_data == null:
		weapon_data = WeaponData.roll_random_weapon()

	_setup_materials()
	pickup_area.body_entered.connect(_on_pickup_area_body_entered)

	# Pop upward and outward like an Anthem loot burst
	var horizontal_dir := Vector3(randf_range(-1.0, 1.0), 0.0, randf_range(-1.0, 1.0)).normalized()
	apply_central_impulse((Vector3.UP * pop_force) + (horizontal_dir * randf_range(1.5, 3.0)))
	apply_torque_impulse(Vector3(randf_range(-2, 2), randf_range(-2, 2), randf_range(-2, 2)))

func _process(delta: float) -> void:
	# Keep the beam pointing straight up regardless of RigidBody tumbling
	beam_anchor.global_rotation = Vector3.ZERO
	engram_mesh.rotate_y(1.8 * delta)

func _setup_materials() -> void:
	var color: Color = weapon_data.get_rarity_color()

	# Glowing faceted crystal material
	var crystal_mat := StandardMaterial3D.new()
	crystal_mat.albedo_color = color
	crystal_mat.roughness = 0.15
	crystal_mat.metallic = 0.4
	crystal_mat.emission_enabled = true
	crystal_mat.emission = color
	crystal_mat.emission_energy_multiplier = 2.5
	engram_mesh.material_override = crystal_mat

	# Unshaded transparent light pillar
	var beam_mat := StandardMaterial3D.new()
	beam_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	beam_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	beam_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	beam_mat.albedo_color = Color(color.r, color.g, color.b, 0.35)
	beam_mat.emission_enabled = true
	beam_mat.emission = color
	beam_mat.emission_energy_multiplier = 3.2
	rarity_beam.material_override = beam_mat

	if floor_light:
		floor_light.light_color = color

func _on_pickup_area_body_entered(body: Node3D) -> void:
	if body.has_method("equip_weapon"):
		# Respect Javelin class restrictions if the player exposes current_archetype
		if "current_archetype" in body and not weapon_data.can_equip(body.current_archetype):
			print("Cannot equip %s on current Javelin!" % weapon_data.weapon_name)
			return

		body.equip_weapon(weapon_data)
		queue_free()
