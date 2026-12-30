extends Control

var _playing: bool = false

func _process(delta):
	# Only check zone + visuals during drag
	if CardMouseHolder.currentCard == null:
		return

	if _is_mouse_inside():
		CardMouseHolder.currentCard.showActionable(true)
		CardMouseHolder.isInsideActionZone = true
	else:
		CardMouseHolder.currentCard.showActionable(false)
		CardMouseHolder.isInsideActionZone = false


func _input(event):
	# Detect release regardless of what Control node is on top
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if not event.pressed:
			_check_card_release()

func _on_mouse_entered() -> void:
	if CardMouseHolder.currentCard:
		CardMouseHolder.currentCard.showActionable(true)

func _on_mouse_exited() -> void:
	if CardMouseHolder.currentCard:
		CardMouseHolder.currentCard.showActionable(false)

func _check_card_release():
	if CardMouseHolder.currentCard == null:
		return

	if _is_mouse_inside():
		_on_card_played(CardMouseHolder.currentCard)

# ------------------------------------------------------------------------------
# Action zone detection
# ------------------------------------------------------------------------------

func _is_mouse_inside() -> bool:
	var global_mouse = get_viewport().get_mouse_position()

	var global_pos = global_position
	var global_scale = get_global_transform_with_canvas().get_scale()
	var global_size = size * global_scale

	var rect = Rect2(global_pos, global_size)
	return rect.has_point(global_mouse)

# ------------------------------------------------------------------------------
# CARD PLAY EVENT
# ------------------------------------------------------------------------------

func _on_card_played(card: cardUI):
	if _playing or card.isPlayed:
		return
	if card.currentCard == null:
		return
	if not Database.can_play(card.currentCard):
		card.show_insufficient_arithmetica()
		return
	_playing = true
	if not Database.spend_arithmetica(card.currentCard):
		_playing = false
		card.show_insufficient_arithmetica()
		return
	AudioManager.play_card()
	card.currentCard.playCard()
	Database.discard_card(card.currentCard)
	card.isPlayed = true
	await card.fadeOutCard()
	$"../DeckNHand".reOrderHand()
	card.queue_free()
	_playing = false
