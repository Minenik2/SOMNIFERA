extends Node
class_name onHoverComponent

@export var card: cardUI
@export var hover_offset: float = -20.0
@export var hover_scale: float = 1.2

var base_z: int

# at the top of the script
var hovered_card: cardUI = null
var hovering = false
var hover_tween: Tween = null

func _ready():
	if card == null:
		return
	call_deferred("_store_original_values")
	card.connect("mouse_entered", Callable(self, "_on_mouse_entered"))
	card.connect("mouse_exited", Callable(self, "_on_mouse_exited"))

func _store_original_values():
	#card.original_position = card.position
	#card.original_scale = card.scale
	base_z = card.z_index

func _on_mouse_entered():
	if hovered_card != null or card.currentState != card.CARDSTATES.IDLE or CardMouseHolder.currentCard != null:
		return  # some other card is already hovered
	hovered_card = card
	card.currentState = card.CARDSTATES.HOVERING
	var player = $"../onHoverSound"
	player.pitch_scale = randf_range(0.9, 1.1)
	player.play()

	if hover_tween != null and hover_tween.is_valid():
		hover_tween.kill()

	# animate hover
	hover_tween = create_tween()
	hover_tween.tween_property(card, "position", card.original_position + Vector2(0, hover_offset), 0.05)
	hover_tween.tween_property(card, "scale", card.original_scale * hover_scale, 0.1)
	#card.position = original_position + Vector2(0, hover_offset)
	#card.scale = original_scale * hover_scale
	card.z_index = base_z + 100

func _on_mouse_exited():
	if card.currentState == card.CARDSTATES.DRAGGING or card.currentState == card.CARDSTATES.DISPLAY:
		return  # not our turn
	
	hovered_card = null
	card.currentState = card.CARDSTATES.IDLE

	if hover_tween != null and hover_tween.is_valid():
		await get_tree().create_timer(0.1).timeout
		hover_tween.kill()

	# reset
	hover_tween = create_tween()
	hover_tween.tween_property(card, "position", card.original_position, 0.05)
	hover_tween.tween_property(card, "scale", card.original_scale, 0.1)
	#card.position = original_position
	#card.scale = original_scale
	card.z_index = base_z

func _drag_back():
	# check if mouse is currently hovering the card
	if is_mouse_over_card():
		card.currentState = card.CARDSTATES.HOVERING
		_on_mouse_entered()
	else:
		card.currentState = card.CARDSTATES.IDLE
		_on_mouse_exited()

func is_mouse_over_card() -> bool:
	var global_mouse_pos = get_viewport().get_mouse_position()

	var global_pos = card.get_global_position()
	var global_scale = card.get_global_transform_with_canvas().get_scale()

	var global_size = card.size * global_scale
	var global_rect = Rect2(global_pos, global_size)

	return global_rect.has_point(global_mouse_pos)
