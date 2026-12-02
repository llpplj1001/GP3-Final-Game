extends CharacterBody2D

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

const SPEED = 100.0

var health : int = 100
var target = null

func _physics_process(delta: float) -> void:
	if target:
		_attack(delta)



func _attack(delta: float) -> void:
	var direction = (target.position - position).normalized()
	position += direction * SPEED * delta
	animated_sprite_2d.play("Run")


func take_damage(damage: int, attacker_position: Vector2) -> void:
	health -= damage
	print(health)
	take_damage_sound.play()
	var knockback_direction = (position - attacker_position).normalized()
	position += knockback_direction * SPEED




func _on_sight_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		print("Player dectected")
		target = body


func _on_sight_body_exited(body: Node2D) -> void:
	if body.name == "Player":
		target = null
		animated_sprite_2d.play("Idel")
