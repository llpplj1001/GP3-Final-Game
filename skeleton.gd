extends CharacterBody2D

# Nodes
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var take_damage_sound: AudioStreamPlayer2D = $TakeDamageSound
@onready var health_bar: Node2D = $HealthBar
@onready var arrow_spawn: Marker2D = $ArrowSpawn
@onready var bow_sprite: AnimatedSprite2D = $"Bow Sprite"
@onready var arrow: Area2D = $Arrow


# Arrow settings
@export var arrow_scene: PackedScene
@export var shoot_cooldown: float = 1.5

# Enemy settings
const SPEED: float = 100.0
const KNOCKBACK_FORCE: float = 100.0
const ATTACK_RANGE: float = 180.0

# Health
var health: int = 100
var is_alive: bool = true

# Player detection
var target: Node2D = null

# Attack
var attack_timer: float = 0.0



func _physics_process(delta: float) -> void:

	if not is_alive:
		return

	if target != null and is_instance_valid(target):
		_attack(delta)
	else:
		velocity = Vector2.ZERO
		move_and_slide()


# Movement and attacking
func _attack(delta: float) -> void:
	var direction := (target.global_position - global_position).normalized()
	var distance := global_position.distance_to(target.global_position)

	attack_timer -= delta

	# Face player
	animated_sprite_2d.flip_h = direction.x < 0
	bow_sprite.flip_h = direction.x < 0

	if distance > ATTACK_RANGE:
		# Move towards player
		velocity = direction * SPEED
		move_and_slide()
		animated_sprite_2d.play("Run")
	else:
		# Stop and shoot
		velocity = Vector2.ZERO
		move_and_slide()
		animated_sprite_2d.play("Idel")

		if attack_timer <= 0:
			attack_timer = shoot_cooldown
			shoot_arrow(direction)


func shoot_arrow(direction: Vector2) -> void:

	bow_sprite.play("Bow")

	await get_tree().create_timer(0.3).timeout

	if not is_alive:
		return

	if arrow_scene == null:
		print("Arrow scene is not assigned!")
		return

	var arrow = arrow_scene.instantiate()
	get_tree().current_scene.add_child(arrow)

ssss	arrow.global_position = arrow_spawn.global_position
	arrow.setup(direction)


# Take damage
func take_damage(damage: int, attacker_position: Vector2) -> void:

	if not is_alive:
		return

	health -= damage
	health_bar.update_health(health)

	if health <= 0:
		_die()

	else:

		take_damage_sound.play()

		var knockback_direction = (global_position - attacker_position).normalized()
		var target_position = global_position + knockback_direction * KNOCKBACK_FORCE

		var tween = create_tween()
		tween.set_ease(Tween.EASE_OUT)
		tween.set_trans(Tween.TRANS_CUBIC)
		tween.tween_property(self, "global_position", target_position, 0.5)


# Death
func _die() -> void:

	is_alive = false
	target = null

	animated_sprite_2d.play("Death")

	take_damage_sound.pitch_scale = 0.5
	take_damage_sound.play()

	$CollisionShape2D.set_deferred("disabled", true)
	$Sight/CollisionShape2D.set_deferred("disabled", true)


# Player enters sight
func _on_sight_body_entered(body: Node2D) -> void:

	if body.name == "Player" and is_alive:
		print("Player detected")
		target = body


# Player leaves sight
func _on_sight_body_exited(body: Node2D) -> void:

	if body == target and is_alive:
		target = null
		velocity = Vector2.ZERO
		animated_sprite_2d.play("Idel")
		
func play_run_animation() -> void:
	if not is_alive:
		return

	animated_sprite_2d.play("Run")
	bow_sprite.play("Idel")
