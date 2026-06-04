extends Area2D
class_name XPOrb

@export var value := 1
@export var magnet_speed := 520.0

var target: Node2D
var magnet_range := 96.0

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	if target == null:
		return

	var distance := global_position.distance_to(target.global_position)
	var target_pickup_range: Variant = target.get("pickup_range")
	if target_pickup_range != null:
		magnet_range = target_pickup_range

	if distance <= magnet_range:
		global_position = global_position.move_toward(target.global_position, magnet_speed * delta)

func _on_body_entered(body: Node) -> void:
	if body.has_method("gain_experience"):
		body.gain_experience(value)
		queue_free()
