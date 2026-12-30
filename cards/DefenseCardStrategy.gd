extends BaseCardStrategy
class_name DefenseCardStrategy

@export var defense: int = 4

func playCard():
	Database.gain_defense(defense)
