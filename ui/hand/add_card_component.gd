extends Node
class_name AddCardComponent

@export var hand: Control                      # The hand container
@export var hand_fan: handFanComponent         # The hand fan arranger component
@export var play_woosh: bool = true            # Should new cards use the woosh?
@export var spawn_offset: Vector2 = Vector2(-500, 0)  # Where new cards spawn from
@export var woosh_speed: float = 4.0           # Speed for the initial animation
@export var initial_draw_count: int = 5
const CARD = preload("uid://de6wukwgf2t8k")

func _ready():
	if hand == null:
		push_error("AddCardComponent: 'hand' is not assigned.")
	if hand_fan == null:
		push_error("AddCardComponent: 'hand_fan' is not assigned.")
	draw_cards(initial_draw_count)

# -------------------------------------------------------------------
# Draw `count` cards from Database, reshuffling discard when empty
# -------------------------------------------------------------------
func draw_cards(count: int):
	# Add every card first, then arrange the fan ONCE. Arranging
	# after each card made each new card re-fan the whole hand with
	# a growing (and therefore shifting) card count, so the last
	# arrangement -- the only one that survived -- was computed
	# from the wrong set of cards.
	var drawn: Array = []
	for _i in count:
		var strategy: BaseCardStrategy = Database.draw_card()
		if strategy == null:
			break
		var card: cardUI = CARD.instantiate()
		card.setupCard(strategy)
		drawn.append(card)
	for card in drawn:
		add_card(card, false)
	if not drawn.is_empty():
		_arrange_fan()

func _arrange_fan() -> void:
	if play_woosh:
		hand_fan._arrange_with_woosh(woosh_speed, spawn_offset)
	else:
		hand_fan._arrange_with_tweens()

# -------------------------------------------------------------------
# PUBLIC: Adds a card to the hand and (optionally) arranges the fan
# -------------------------------------------------------------------
func add_card(card: Control, arrange: bool = true):
	if card == null:
		push_error("AddCardComponent.add_card(): card is null")
		return

	if hand == null or hand_fan == null:
		push_error("AddCardComponent: Missing references")
		return

	# Add card to hand container
	hand.add_child(card)

	if arrange:
		_arrange_fan()
