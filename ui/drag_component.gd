extends Node
class_name dragComponent

@export var card: cardUI
@export var drag_rotation_strength: float = 8.0   # how much it tilts while dragging
@export var drag_smoothness: float = 0.15         # tween speed
@export var return_smoothness: float = 0.2

var dragging := false
var drag_offset := Vector2.ZERO
var drag_tween: Tween

func _ready():
	if card == null:
		return

	card.connect("gui_input", Callable(self, "_on_gui_input"))

func _store_original_state():
	card.original_position = card.position
	card.original_rotation = card.rotation

func _on_gui_input(event):
	if event is InputEventMouseButton and card.currentState != card.CARDSTATES.DISPLAY:
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			_start_drag(event.position)
		elif not event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			_stop_drag()

	elif event is InputEventMouseMotion:
		if dragging:
			_drag(event.position)

func _start_drag(mouse_pos: Vector2):
	# Unaffordable cards cannot be dragged into the action zone.
	var database: Variant = get_node_or_null("/root/Database")
	if card.currentCard == null or database == null:
		return
	if not database.can_play(card.currentCard):
		card.show_insufficient_arithmetica()
		return

	dragging = true
	card.currentState = card.CARDSTATES.DRAGGING

	CardMouseHolder.currentCard = card
	var global_mouse = card.get_global_mouse_position()

	# convert global mouse → local card space
	drag_offset = card.get_global_transform().affine_inverse() * global_mouse

	if drag_tween and drag_tween.is_valid():
		drag_tween.kill()

	card.z_index += 200


func _drag(mouse_pos: Vector2):
	var global_mouse = card.get_global_mouse_position()

	# convert mouse to parent's local space
	var parent_local = card.get_parent().get_global_transform().affine_inverse() * global_mouse

	var target_pos = parent_local - drag_offset

	# dragging tilt
	var tilt = (target_pos.x - card.position.x) * 0.1
	tilt = clamp(tilt, -drag_rotation_strength, drag_rotation_strength)

	if drag_tween and drag_tween.is_valid():
		drag_tween.kill()

	drag_tween = create_tween()
	drag_tween.tween_property(card, "position", target_pos, drag_smoothness)
	drag_tween.parallel().tween_property(card, "rotation", deg_to_rad(tilt), drag_smoothness)

func _stop_drag():
	if not dragging:
		return
	dragging = false
	CardMouseHolder.currentCard = null
	
	if CardMouseHolder.isInsideActionZone:
		return

	if drag_tween and drag_tween.is_valid():
		drag_tween.kill()

	# smoothly return card to original position/rotation
	drag_tween = create_tween()
	drag_tween.tween_property(card, "position", card.original_position, return_smoothness)
	drag_tween.parallel().tween_property(card, "rotation", card.original_rotation, return_smoothness)

	# restore z-index AFTER tween finishes
	#drag_tween.tween_callback(Callable(self, "_restore_z"))
	drag_tween.tween_callback(Callable($"../onHoverComponent", "_drag_back"))

func _restore_z():
	card.z_index -= 200
