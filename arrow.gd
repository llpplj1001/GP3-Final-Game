
extends Area2D

@export var speed: float = 350.0
@export var damage: int = 10

var direction: Vector2 = Vector2.RIGHT


# Set arrow direction when spawned
func setup(dir: Vector2) -> void:
	direction = dir.normalized()
	rotation = direction.angle()


# Move arrow
func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta


# Detect collision
func _on_body_entered(body: Node2D) -> void:

	if not is_instance_valid(body):
		queue_free()
		return

	# Damage player
	if body.name == "Player":
		if body.has_method("take_damage"):
			body.take_damage(damage, global_position)

	# Destroy arrow
	queue_free()
