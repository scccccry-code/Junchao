extends CharacterBody2D
class_name Player

signal died
signal leveled_up

@export var speed := 260.0
@export var max_health := 100
@export var pickup_range := 96.0

var health := max_health
var hurt_cooldown := 0.0
var level := 1
var experience := 0
var experience_to_next := 5
var damage_multiplier := 1.0
var attack_speed_multiplier := 1.0
var armor := 0

func _physics_process(delta: float) -> void:
	var input_vector := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = input_vector * speed
	move_and_slide()

	hurt_cooldown = max(0.0, hurt_cooldown - delta)

func take_damage(amount: int) -> void:
	if hurt_cooldown > 0.0:
		return

	health -= max(1, amount - armor)
	hurt_cooldown = 0.35
	if health <= 0:
		died.emit()

func gain_experience(amount: int) -> void:
	experience += amount
	while experience >= experience_to_next:
		experience -= experience_to_next
		level += 1
		experience_to_next = int(ceil(float(experience_to_next) * 1.35 + 2.0))
		leveled_up.emit()

func apply_upgrade(upgrade_id: String) -> void:
	match upgrade_id:
		"damage":
			damage_multiplier += 0.15
		"attack_speed":
			attack_speed_multiplier += 0.15
		"max_health":
			max_health += 15
			health = min(max_health, health + 15)
		"move_speed":
			speed += 22.0
		"pickup_range":
			pickup_range += 36.0
		"armor":
			armor += 1
