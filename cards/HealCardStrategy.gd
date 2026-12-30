extends BaseCardStrategy
class_name HealCardStrategy

@export var heal_amount: int = 4

func playCard():
	Database.heal_player(heal_amount)
