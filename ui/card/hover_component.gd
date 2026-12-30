extends Node

@export var hand: Control
@export var spread: float = 50.0
@export var arc_height: float = 40.0
@export var rotation_strength: float = 6.0

func _ready():
	if hand == null:
		hand = get_parent() as Control
	arrange_cards()

func arrange_cards():
	if hand == null:
		return

	var cards: Array[Node] = hand.get_children()
	var count: int = cards.size()
	if count == 0:
		return

	var mid: float = float(count - 1) / 2.0

	for i: int in range(count):
		var card: Node = cards[i]        # <-- FIXED: explicitly Node
		if not (card is Control):
			continue

		var card_ctrl: Control = card as Control  # <-- FIXED: explicit type

		var offset: float = float(i) - mid
		var x: float = offset * spread
		var y: float = -pow(offset, 2.0) * (arc_height / pow(mid + 0.1, 2.0))

		var pos := Vector2(
			hand.size.x / 2.0 + x - card_ctrl.size.x / 2.0,
			hand.size.y + y - card_ctrl.size.y
		)

		card_ctrl.position = pos
		card_ctrl.rotation = deg_to_rad(offset * rotation_strength)
