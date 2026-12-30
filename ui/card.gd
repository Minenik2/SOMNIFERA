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

func fadeOutCard():
	await fade_out_component.fade_out()
