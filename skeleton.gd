extends CharacterBody2D

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var take_damage_sound: AudioStreamPlayer2D = $TakeDamageSound
@onready var health_bar: Node2D = $HealthBar

@export var arrow_scene: PackedScene

@onready var bow_sprite: AnimatedSprite2D = $BowSprite
@onready var arrow_spawn: Marker2D = $ArrowSpawn

var attack_cooldown: float = 1.5
var attack_timer: float = 0.0

const ATTACK_RANGE: float = 180.0






const SPEED = 100.0
const KNOCKBACK_FORCE: int = 100

var is_alive: bool = true


var health : int = 100
var target = null


func _physics_process(delta: float) -> void:
	if is_alive and target:
		_attack(delta)


func _attack(delta: float) -> void:
	var direction = (target.global_position - global_position).normalized()
	var distance = global_position.distance_to(target.global_position)

	attack_timer -= delta

	if distance > ATTACK_RANGE:
		# Move towards player
		velocity = direction * SPEED
		move_and_slide()
		animated_sprite_2d.play("Run")
	else:
		# Stop moving and shoot
		velocity = Vector2.ZERO
		animated_sprite_2d.play("Idel")

		if attack_timer <= 0:
			shoot_arrow(direction)
			attack_timer = attack_cooldown

	# Face the player
	animated_sprite_2d.flip_h = direction.x < 0
	bow_sprite.flip_h = direction.x < 0


func shoot_arrow(direction: Vector2) -> void:
	bow_sprite.play("Bow")

	var arrow = arrow_scene.instantiate()

	get_tree().current_scene.add_child(arrow)

	arrow.global_position = arrow_spawn.global_position
	arrow.setup(direction)


func take_damage(damage: int, attacker_position: Vector2) -> void:
	health -= damage
	health_bar.update_health(health)
	if health <= 0:
		_die()
	else:
	
		take_damage_sound.play()
		var knockback_direction = (position - attacker_position).normalized()
		var target_position = position + knockback_direction * KNOCKBACK_FORCE
		var tween = create_tween()
		tween.set_ease(Tween.EASE_OUT)
		tween.set_trans(Tween.TRANS_CUBIC)
		tween.tween_property(self,"position",target_position, 0.5)




func _die() -> void:
	is_alive = false
	animated_sprite_2d.play("Death")
	take_damage_sound.pitch_scale = 0.5
	take_damage_sound.play()

	$CollisionShape2D.set_deferred("disabled", true)
	$Sight/CollisionShape2D.set_deferred("disabled", true)


func _on_sight_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		print("Player dectected")
		target = body


func _on_sight_body_exited(body: Node2D) -> void:
	if body.name == "Player" and is_alive:
		target = null
		animated_sprite_2d.play("Idel")
