
extends Resource
class_name EnemyAction

@export_group("Action")
@export var intent: IntentComponent.Intent = IntentComponent.Intent.ATTACK
@export var spell: spellWrapper

@export_group("Selection Weight")
@export_range(0.0, 100.0, 0.1) var weight: float = 50.0

@export_group("HP Requirements")
@export_range(0.0, 1.0, 0.01) var min_hp_percent: float = 0.0
@export_range(0.0, 1.0, 0.01) var max_hp_percent: float = 1.0


func can_use(enemy: Enemy) -> bool:
	if enemy == null:
		return false

	if enemy.max_hp <= 0:
		return false

	if weight <= 0.0:
		return false

	var hp_percent: float = float(enemy.current_hp) / float(enemy.max_hp)

	return (
		hp_percent >= min_hp_percent
		and hp_percent <= max_hp_percent
	)
