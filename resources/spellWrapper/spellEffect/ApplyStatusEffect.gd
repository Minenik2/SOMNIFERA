extends BaseSpellEffect
class_name ApplyStatusEffect

@export var status_data: StatusEffectData


func apply_effect(
	caster: SpellActor,
	receiver: SpellActor,
	_spellContext: SpellContext
) -> Array:
	var currentTarget: SpellActor = pick_target(caster, receiver)
	if currentTarget.is_dead:
		return dead_result(currentTarget)
	if status_data == null:
		return [false, "No status effect assigned"]

	currentTarget.apply_status(status_data)

	return [
		true,
		", afflicted with [color=purple]%s[/color] for %d turns" % [
			status_data.status_name,
			status_data.duration
		]
	]


func get_description(_caster: SpellActor) -> String:
	var target_name: String = "an enemy"
	if targetEffect == TARGETING.CASTER:
		target_name = "yourself"
	if status_data == null:
		return "Apply a status to %s" % target_name
	return "Apply %s to %s for %d turns" % [
		status_data.status_name,
		target_name,
		status_data.duration
	]


func get_scaling_description(caster: SpellActor) -> String:
	return get_description(caster)
