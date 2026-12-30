extends BaseCardStrategy
class_name AttackCardStrategy

@export var damage: int = 1

func playCard():
	Database.apply_damage_to_enemy(damage)
