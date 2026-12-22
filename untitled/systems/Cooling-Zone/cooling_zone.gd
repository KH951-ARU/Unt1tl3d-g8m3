extends Area3D

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node3D) -> void:
	if "in_cooling_water" in body:
		body.in_cooling_water = true
		print("Entered cooling water")

func _on_body_exited(body: Node3D) -> void:
	if "in_cooling_water" in body:
		body.in_cooling_water = false
		print("Exited cooling water")
