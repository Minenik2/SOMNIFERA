
extends BaseSpellEffect
class_name DebuffEffect

@export var stat_debuff: CharacterStats.BUFFABLE_STATS
@export var debuff_amount: float = 0.0
@export var debuff_type: StatBuff.BuffType = StatBuff.BuffType.ADD


func apply_effect(
	caster: CharacterStats,
	reciever: CharacterStats,
	_characterIcon: turnIcon,
	_enemy_sprite: enemyIcon,
	context: SpellContext
) -> Array:
	var currentTarget: CharacterStats = caster

	if targetEffect == TARGETING.RECIEVER:
		currentTarget = reciever

	if currentTarget.is_dead:
		return [false, "[color=red]%s[/color] is dead!" % currentTarget.character_name]

	# Check whether the target already has this debuff.
	for buff in currentTarget.active_buffs:
		if buff.stat_buff == stat_debuff and buff.is_debuff:
			return [
				false,
				"[color=red]%s[/color] already has this debuff!" % currentTarget.character_name
			]

	# Create and apply the debuff.
	var debuff := StatBuff.new()
	debuff.stat_buff = stat_debuff
	debuff.buff_amount = debuff_amount
	debuff.buff_type = debuff_type
	debuff.is_debuff = true

	currentTarget.add_buff(debuff)

	context.last_effect_amount = int(debuff_amount)

	return [
		true,
		", reducing %s's %s by %s" % [
			currentTarget.character_name,
			get_stat_name(),
			debuff_amount
		]
	]


func get_stat_name() -> String:
	match stat_debuff:
		CharacterStats.BUFFABLE_STATS.attack_power:
			return "Attack Power"
		CharacterStats.BUFFABLE_STATS.defense:
			return "Defense"
		CharacterStats.BUFFABLE_STATS.max_hp:
			return "Max HP"

	return "Unknown Stat"


func get_description(_caster: CharacterStats) -> String:
	var target_name: String = "an enemy"

	if targetEffect == TARGETING.CASTER:
		target_name = "yourself"

	return "Reduce %s's %s by %s" % [
		target_name,
		get_stat_name(),
		debuff_amount
	]


func get_scaling_description(_caster: CharacterStats) -> String:
	return get_description(_caster)
