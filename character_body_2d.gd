extends CharacterBody2D


const SPEED = 300.0

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var swingsword: AudioStreamPlayer2D = $Swingsword
@onready var hitbox: Area2D = $Hitbox



var last_direction: Vector2 = Vector2.RIGHT
var is_attacking: bool = false
var hitbox_offset: Vector2


var attack_direction: Vector2 = Vector2.RIGHT


func _ready() -> void:
	hitbox_offset = hitbox.position



func _physics_process(delta: float) -> void:
	hitbox.monitoring = false
	if not is_attacking:
		process_movement()
		move_and_slide()
	if Input.is_action_just_pressed("attack") and not is_attacking:
		attack()



func process_movement():
	var direction := Input.get_vector("Left", "Right", "Up", "Down")
	
	if direction != Vector2.ZERO:
		velocity = direction * SPEED
		last_direction = direction
	else:
		velocity = Vector2.ZERO

	process_animation(last_direction)
	
	
func process_animation(direction):
	if is_attacking:
		return
	if velocity != Vector2.ZERO:
		play_animation("running", last_direction)
	else:
		play_animation("Idel", last_direction)



func play_animation(prefix: String, dir: Vector2):
	if abs(dir.x) > abs(dir.y):
		animated_sprite_2d.flip_h = dir.x < 0
		animated_sprite_2d.play(prefix + "_side")

	elif dir.y < 0:
		animated_sprite_2d.flip_h = false
		animated_sprite_2d.play(prefix + "_up")

	else:
		animated_sprite_2d.flip_h = false
		animated_sprite_2d.play(prefix + "_down")
		
		
		

func attack():
	is_attacking = true
	hitbox.monitoring = true
	attack_direction = (get_global_mouse_position() - global_position).normalized()

	last_direction = attack_direction


	hitbox.position = attack_direction * 30.0

	play_animation("pierce", attack_direction)

func _on_animated_sprite_2d_animation_finished() -> void:
	if is_attacking:
		is_attacking = false


func update_hitbox_offset():
	var x := hitbox_offset.x
	var y := hitbox_offset.y
	
	
	match last_direction:
		Vector2.LEFT:
			hitbox.position = Vector2(-x, y)
		Vector2.RIGHT:
			hitbox.position = Vector2(x, y)
		Vector2.UP:
			hitbox.position = Vector2(y, -x)
		Vector2.DOWN:
			hitbox.position = Vector2(-y, x)


func _on_hitbox_body_entered(body: Node2D) -> void:
	if is_attacking:
		print("HIT!")
