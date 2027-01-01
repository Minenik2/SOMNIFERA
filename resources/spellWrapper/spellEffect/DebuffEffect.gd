extends BaseSpellEffect
class_name DebuffEffect

@export var stat_debuff: SpellActor.BUFFABLE_STATS = SpellActor.BUFFABLE_STATS.attack_power
@export var debuff_amount: float = 0.0
@export var debuff_type: StatBuff.BuffType = StatBuff.BuffType.ADD


func apply_effect(
	caster: SpellActor,
	receiver: SpellActor,
	context: SpellContext
) -> Array:
	var currentTarget: SpellActor = pick_target(caster, receiver)
	if currentTarget.is_dead:
		return dead_result(currentTarget)

	for buff in currentTarget.active_buffs:
		if buff.stat_buff == stat_debuff and buff.is_debuff:
			return [
				false,
				"[color=red]%s[/color] already has this debuff!" % currentTarget.display_name
			]

	var debuff := StatBuff.new(stat_debuff, debuff_amount, debuff_type, true)
	currentTarget.add_buff(debuff)
	context.last_effect_amount = int(debuff_amount)

	return [
		true,
		", reducing %s's %s by %s" % [
			currentTarget.display_name,
			get_stat_name(),
			debuff_amount
		]
	]


func get_stat_name() -> String:
	match stat_debuff:
		SpellActor.BUFFABLE_STATS.attack_power:
			return "Attack Power"
		SpellActor.BUFFABLE_STATS.defense:
			return "Defense"
		SpellActor.BUFFABLE_STATS.max_hp:
			return "Max HP"
		SpellActor.BUFFABLE_STATS.arithmetica_max:
			return "Max Arithmetica"
	return "Unknown Stat"


func get_description(_caster: SpellActor) -> String:
	var target_name: String = "an enemy"
	if targetEffect == TARGETING.CASTER:
		target_name = "yourself"
	return "Reduce %s's %s by %s" % [target_name, get_stat_name(), debuff_amount]


func get_scaling_description(_caster: SpellActor) -> String:
	return get_description(_caster)
