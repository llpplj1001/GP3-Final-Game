extends CharacterBody2D


const SPEED = 300.0

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

var last_direction: Vector2 = Vector2.RIGHT

var is_attacking: bool = false

func _physics_process(delta: float) -> void:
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
	
	print("Attack")
	var mouse_direction = (get_global_mouse_position() - global_position).normalized()
	last_direction = mouse_direction
	play_animation("pierce", last_direction)

func _on_animated_sprite_2d_animation_finished() -> void:
	if is_attacking:
		is_attacking = false
