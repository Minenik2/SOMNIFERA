extends BaseSpellEffect
class_name ApplyStatusEffect

@export var status_data: StatusEffectData


func apply_effect(
	caster: CharacterStats,
	reciever: CharacterStats,
	_characterIcon: turnIcon,
	_enemy_sprite: enemyIcon,
	_spellContext: SpellContext
) -> Array:
	var currentTarget: CharacterStats = caster

	if targetEffect == TARGETING.RECIEVER:
		currentTarget = reciever

	if currentTarget.is_dead:
		return [false, "[color=red]%s[/color] is dead!" % currentTarget.character_name]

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


func get_description(_caster: CharacterStats) -> String:
	var target_name: String = "an enemy"

	if targetEffect == TARGETING.CASTER:
		target_name = "yourself"

	return "Apply %s to %s for %d turns" % [
		status_data.status_name,
		target_name,
		status_data.duration
	]


func get_scaling_description(caster: CharacterStats) -> String:
	return get_description(caster)
