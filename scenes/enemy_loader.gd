extends Node
class_name EnemyLoader

## Enemy resource loaded when the battle scene starts.
## Assign another Enemy resource here to use a different enemy.
@export var enemy: Enemy = preload("res://resources/enemies/rat1.tres")


## Initializes a fresh copy of the selected enemy and installs its combat stats.
func load_enemy() -> Enemy:
	if enemy == null:
		push_error("EnemyLoader: no enemy resource assigned.")
		return null

	var loaded_enemy: Enemy = enemy.duplicate() as Enemy
	Database.set_enemy(loaded_enemy)
	return loaded_enemy
