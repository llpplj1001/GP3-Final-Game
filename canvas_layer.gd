extends CanvasLayer

const HEART_FULL: Texture2D = preload("res://Ninja Adventure - Asset Pack/Ninja Adventure - Asset Pack/Ui/Receptacle/IconHeart.png")
# Change this to your empty heart image
const HEART_EMPTY: Texture2D = preload("res://Ninja Adventure - Asset Pack/Ninja Adventure - Asset Pack/Ui/Receptacle/Heart3.png")

@onready var fade_overlay: ColorRect = $FadeOverlay
@onready var hearts_container: HBoxContainer = $Hearts

var hearts_left: int = 5

func _ready() -> void:
	add_to_group("hud")
	_update_hearts()

func lose_heart() -> void:
	if hearts_left <= 0:
		return
	hearts_left -= 1
	_update_hearts()
	if hearts_left == 0:
		print("Player died")  # replace with your death logic

func _update_hearts() -> void:
	var nodes := hearts_container.get_children()
	for i in nodes.size():
		nodes[i].texture = HEART_FULL if i < hearts_left else HEART_EMPTY

func fade(to_alpha: float) -> void:
	var tween := create_tween()
	tween.tween_property(fade_overlay, "modulate:a", to_alpha, 1.5)
	await tween.finished
