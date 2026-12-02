extends CharacterBody2D


const SPEED = 300.0

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

var last_direction: Vector2 = Vector2.RIGHT

var is_attacking: bool = false

func _physics_process(delta: float) -> void:
	process_movement()
	move_and_slide()
	if Input.is_action_just_pressed("attack"):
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
	if velocity != Vector2.ZERO:
		play_animation("running", last_direction)
	else:
		play_animation("Idel", last_direction)



func play_animation(prefix: String, dir: Vector2):
	if dir.x != 0:
		animated_sprite_2d.flip_h = dir.x < 0
		animated_sprite_2d.play(prefix + "_side")
	elif dir.y < 0:
		animated_sprite_2d.play(prefix + "_up")
	elif dir.y > 0:
		animated_sprite_2d.play(prefix + "_down")
		
		
		
func attack():
	is_attacking = true
	play_animation("Attack", last_direction)
	print("Attack")
	
