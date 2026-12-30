extends Control
@onready var deck_piles: Control = $".."
@onready var card_container: GridContainer = $PanelContainer/ScrollContainer/cardContainer
const CARD = preload("uid://de6wukwgf2t8k")

func _on_deck_deck_pressed() -> void:
	deck_piles.visible = !deck_piles.visible
	showDrawPile()

func showDrawPile():
	$HBoxContainer/drawPile.disabled = true
	$HBoxContainer/discardPile.disabled = false
	AudioManager.playHit()
	for child in card_container.get_children():
		card_container.remove_child(child)
		child.queue_free()
	for card in Database.playerDrawPile:
		var newCard: cardUI = CARD.instantiate()
		newCard.currentState = cardUI.CARDSTATES.DISPLAY
		newCard.setupCard(card)
		card_container.add_child(newCard)

func showDiscardPile():
	$HBoxContainer/drawPile.disabled = false
	$HBoxContainer/discardPile.disabled = true
	AudioManager.playHit()
	for child in card_container.get_children():
		card_container.remove_child(child)
		child.queue_free()
	for card in Database.playerDiscardPile:
		var newCard: cardUI = CARD.instantiate()
		newCard.currentState = cardUI.CARDSTATES.DISPLAY
		newCard.setupCard(card)
		card_container.add_child(newCard)
