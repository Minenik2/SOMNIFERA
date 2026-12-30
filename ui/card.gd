extends Control
class_name cardUI

@onready var fade_out_component: fadeOutComponent = $fadeOutComponent
@onready var on_hover_component: onHoverComponent = $onHoverComponent
@onready var drag_component: dragComponent = $dragComponent

enum CARDSTATES {
	HOVERING,
	IDLE,
	DRAGGING,
	DISPLAY
}
# display state is when the card is visible only in discard piles etc

var currentState: CARDSTATES = CARDSTATES.IDLE
var currentCard: BaseCardStrategy

var isPlayed = false
var insufficient_label: Label
var insufficient_tween: Tween
var original_position: Vector2
var original_scale: Vector2
var original_rotation := 0.0
var original_z_index = self.z_index

func setupCard(card: BaseCardStrategy):
	%cardCost.text = str(card.arithmetica_cost)
	%cardName.text = card.card_name
	%cardDescription.text = card.card_description
	currentCard = card

func showActionable(showIt: bool = true):
	$ColorRect.visible = showIt

func show_insufficient_arithmetica():
	if insufficient_label == null:
		insufficient_label = Label.new()
		insufficient_label.name = "InsufficientArithmetica"
		insufficient_label.text = "Insufficient Arithmetica"
		insufficient_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		insufficient_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		insufficient_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		insufficient_label.add_theme_font_size_override("font_size", 18)
		insufficient_label.add_theme_color_override("font_color", Color(1.0, 0.35, 0.3, 1.0))
		insufficient_label.add_theme_color_override("font_outline_color", Color.BLACK)
		insufficient_label.add_theme_constant_override("outline_size", 6)
		insufficient_label.z_index = 200
		add_child(insufficient_label)

	insufficient_label.position = Vector2(0, -42)
	insufficient_label.size = Vector2(size.x, 32)
	insufficient_label.visible = true
	insufficient_label.modulate = Color.WHITE
	insufficient_label.scale = Vector2(0.5, 0.5)
	insufficient_label.pivot_offset = insufficient_label.size * 0.5

	if insufficient_tween != null and insufficient_tween.is_valid():
		insufficient_tween.kill()

	# Pop in, hold briefly, then fade away. Restarting on another failed
	# attempt makes the warning easy to notice without blocking the card.
	insufficient_tween = create_tween()
	insufficient_tween.tween_property(insufficient_label, "scale", Vector2(1.15, 1.15), 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	insufficient_tween.tween_property(insufficient_label, "scale", Vector2.ONE, 0.08)
	insufficient_tween.tween_interval(0.65)
	insufficient_tween.tween_property(insufficient_label, "modulate:a", 0.0, 0.2)
	insufficient_tween.tween_callback(func() -> void: insufficient_label.visible = false)

func fadeOutCard():
	await fade_out_component.fade_out()
