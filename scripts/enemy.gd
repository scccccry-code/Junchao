extends CharacterBody2D
class_name Enemy

signal killed

@export var speed := 105.0
@export var max_health := 3
@export var touch_damage := 8
@export var experience_value := 1

var target: Node2D
var health := max_health

func _ready() -> void:
	add_to_group("enemies")

func _physics_process(_delta: float) -> void:
	if target == null:
		return

	velocity = (target.global_position - global_position).normalized() * speed
	move_and_slide()

	for collision_index in get_slide_collision_count():
		var collision := get_slide_collision(collision_index)
		var collider := collision.get_collider()
		if collider != null and collider.has_method("take_damage"):
			collider.take_damage(touch_damage)

func take_damage(amount: int) -> void:
	health -= amount
	if health <= 0:
		killed.emit()
		queue_free()
