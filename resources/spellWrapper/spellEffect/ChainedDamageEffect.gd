extends BaseSpellEffect
class_name ChainedDamageEffect

enum VALUE_SOURCE {
	ARITHMETICA_DRAINED,
	DAMAGE_DEALT,
	HP_RESTORED,
	ARITHMETICA_RESTORED,
	LAST_EFFECT
}

@export var value_source: VALUE_SOURCE = VALUE_SOURCE.ARITHMETICA_DRAINED
@export var multiplier: float = 3.0
@export var base_damage: int = 0


func apply_effect(
	caster: SpellActor,
	receiver: SpellActor,
	context: SpellContext
) -> Array:
	var currentTarget: SpellActor = pick_target(caster, receiver)
	if currentTarget.is_dead:
		return [false, "%s is dead!" % currentTarget.display_name]

	var source_amount: int = 0
	match value_source:
		VALUE_SOURCE.ARITHMETICA_DRAINED:
			source_amount = context.arithmetica_drained
		VALUE_SOURCE.DAMAGE_DEALT:
			source_amount = context.damage_dealt
		VALUE_SOURCE.HP_RESTORED:
			source_amount = context.hp_restored
		VALUE_SOURCE.ARITHMETICA_RESTORED:
			source_amount = context.arithmetica_restored
		VALUE_SOURCE.LAST_EFFECT:
			source_amount = context.last_effect_amount

	var damage: int = maxi(0, base_damage + floori(source_amount * multiplier))
	var actual_damage: int = currentTarget.take_damage(damage)
	context.damage_dealt += actual_damage
	context.last_effect_amount = actual_damage

	return [
		true,
		", dealing [color=red]%d[/color] damage" % actual_damage,
		actual_damage
	]


func get_target_name() -> String:
	if targetEffect == TARGETING.CASTER:
		return "yourself"
	return "an enemy"


func get_description(_caster: SpellActor) -> String:
	var source_name: String = get_source_name()
	var target_name: String = get_target_name()
	if base_damage > 0:
		return "Deal %d + (%s x %.0f) damage to %s" % [base_damage, source_name, multiplier, target_name]
	return "Deal %s x %.0f damage to %s" % [source_name, multiplier, target_name]


func get_scaling_description(_caster: SpellActor) -> String:
	return get_description(_caster)


func get_source_name() -> String:
	match value_source:
		VALUE_SOURCE.ARITHMETICA_DRAINED:
			return "Arithmetica drained"
		VALUE_SOURCE.DAMAGE_DEALT:
			return "damage dealt"
		VALUE_SOURCE.HP_RESTORED:
			return "HP restored"
		VALUE_SOURCE.ARITHMETICA_RESTORED:
			return "Arithmetica restored"
		VALUE_SOURCE.LAST_EFFECT:
			return "previous effect amount"
	return "previous effect amount"
