extends RefCounted
class_name IntentComponent

enum Intent {
	ATTACK,
	DEFEND,
	CAST_SPELL,
	HEAL,
	BUFF,
	DEBUFF
}

var current_intent: Intent = Intent.ATTACK
var current_action: EnemyAction = null
var intent_spell: spellWrapper = null


func declare_intent(enemy: Enemy) -> void:
	var available_actions: Array[EnemyAction] = []
	var total_weight: float = 0.0

	current_action = null
	intent_spell = null

	for action in enemy.actions:
		if action == null:
			continue

		if action.can_use(enemy) and action.weight > 0:
			available_actions.append(action)
			total_weight += action.weight

	if available_actions.is_empty():
		current_intent = Intent.ATTACK
		return

	var roll: float = randf_range(0.0, total_weight)

	for action in available_actions:
		roll -= action.weight

		if roll <= 0.0:
			current_action = action
			current_intent = action.intent
			intent_spell = action.spell
			return

	# Fallback for floating-point precision.
	current_action = available_actions.back()
	current_intent = current_action.intent
	intent_spell = current_action.spell


func get_intent_text(enemy: Enemy) -> String:
	match current_intent:
		Intent.ATTACK:
			return "Attacking for %d damage" % enemy.attack_power

		Intent.DEFEND:
			return "Preparing to defend"

		Intent.CAST_SPELL:
			return "Preparing to cast a spell"

		Intent.HEAL:
			return "Preparing to heal"

		Intent.BUFF:
			return "Preparing to gain a buff"

		Intent.DEBUFF:
			return "Preparing to apply a debuff"

	return "Unknown intent"


func get_intent_name() -> String:
	return Intent.keys()[current_intent].capitalize()
