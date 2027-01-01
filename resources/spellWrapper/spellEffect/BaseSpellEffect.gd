extends Resource
class_name BaseSpellEffect

enum TARGETING {
	CASTER,
	RECIEVER
}

enum SCALING_STAT {
	NONE,
	STRENGTH,
	INTELLIGENCE,
	VITALITY,
	DEXTERITY,
	FAITH
}

# Who does this effect target?
@export var targetEffect = TARGETING.CASTER


func pick_target(caster: SpellActor, receiver: SpellActor) -> SpellActor:
	if targetEffect == TARGETING.RECIEVER:
		return receiver
	return caster


func dead_result(target: SpellActor) -> Array:
	return [false, "[color=red]%s[/color] is dead!" % target.display_name]


func calculate_scaled(base_amount: int, caster: SpellActor, scaling_stat: int, percent: int) -> int:
	if scaling_stat == SCALING_STAT.NONE:
		return base_amount
	return base_amount + floori(caster.get_scaling_value(scaling_stat) * percent / 100.0)


# Override this in child effects.
func apply_effect(
	_caster: SpellActor,
	_receiver: SpellActor,
	_context: SpellContext
) -> Array:
	return [false, "Effect has no implementation"]


# Override this in child effects.
func get_description(_caster: SpellActor) -> String:
	return "Do x nothing"


# Override this in child effects.
func get_scaling_description(_caster: SpellActor) -> String:
	return "Do (50% INT) nothing"
