extends TextureRect

@export var outline_thickness: float = 2.0
@export var pressed_brightness: float = 0.7  # 1.0 = full, 0.7 = dim
@export var hover_color: Color = Color.WHITE
@export var normal_color: Color = Color(1, 1, 1)

@export var texture_normal: Texture2D
@export var texture_hover: Texture2D

var outline: StyleBoxTexture
var tween: Tween

signal deckPressed

func _ready():
	mouse_filter = Control.MOUSE_FILTER_STOP

	connect("mouse_entered", _on_hover_enter)
	connect("mouse_exited", _on_hover_exit)
	connect("gui_input", _on_gui_input)


func _on_hover_enter():
	texture = texture_hover


func _on_hover_exit():
	texture = texture_normal


func _on_gui_input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			AudioManager.playHit()
			modulate = Color(0.401, 0.401, 0.401, 1.0)
			deckPressed.emit()
		else:
			_animate_brightness(1.0)


# --- Animation helpers --------------------------------------------------------

func _animate_outline(target_alpha: float):
	if tween: tween.kill()
	tween = create_tween()

	tween.tween_property(
		outline, "modulate_color",
		Color(hover_color.r, hover_color.g, hover_color.b, target_alpha),
		0.15
	)


func _animate_brightness(value: float):
	if tween: tween.kill()
	tween = create_tween()
	tween.tween_property(self, "modulate", Color(value, value, value), 0.12)
