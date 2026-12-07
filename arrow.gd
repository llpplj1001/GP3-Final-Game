extends Area2D

@export var speed: float = 350.0
@export var damage: int = 10

var direction: Vector2 = Vector2.RIGHT

func setup(dir: Vector2):
	direction = dir.normalized()
	rotation = direction.angle()


func _physics_process(delta):
	global_position += direction * speed * delta


func _on_body_entered(body: Node2D):
	if body.is_in_group("player"):
		if body.has_method("take_damage"):
			body.take_damage(damage)

	queue_free()
