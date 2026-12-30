extends Control
class_name DeckNHand

@onready var hand_fan: handFanComponent = $hand/HandFan

func reOrderHand():
	hand_fan._arrange_with_tweens()
