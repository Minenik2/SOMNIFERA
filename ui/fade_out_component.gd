extends Node
class_name fadeOutComponent

@export var card: cardUI
@export var fade_duration: float = 0.35
@export var fade_to: float = 0.0  # target alpha

var fade_tween: Tween

func fade_out():
	if card == null:
		push_error("FadeOut: No card assigned.")
		return

	# Kill previous tween if still running
	if fade_tween and fade_tween.is_valid():
		fade_tween.kill()

	fade_tween = create_tween()
	fade_tween.tween_property(
		card, 
		"modulate", 
		Color(card.modulate.r, card.modulate.g, card.modulate.b, fade_to),
		fade_duration
	)
	
	# Wait until tween ends
	await fade_tween.finished
	print("deleted")
	$"..".isPlayed = true
	$"..".hide()
	
