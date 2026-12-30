extends BaseSpellEffect
class_name DrainMPEffect

enum DRAIN_TYPE { FLAT, PERCENTAGE }
enum DRAIN_BASIS { MAX_MP, CURRENT_MP }

@export var drain_type: DRAIN_TYPE = DRAIN_TYPE.FLAT
@export var drain_basis: DRAIN_BASIS = DRAIN_BASIS.MAX_MP

@export var drain_amount: int = 0
@export_range(0, 100) var drain_percentage: int = 100

@export var scaling_stat: SCALING_STAT = SCALING_STAT.NONE
@export var scaling_precent: int = 100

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

	if currentTarget.current_mp <= 0:
		return [false, "[color=red]%s[/color] has no MP!" % currentTarget.character_name]

	var amount: int = maxi(0, calculate_amount(caster, currentTarget))
	var previous_mp: int = currentTarget.current_mp

	currentTarget.current_mp = maxi(
		currentTarget.current_mp - amount,
		0
	)

	var drained: int = previous_mp - currentTarget.current_mp

	context.mana_drained += drained
	context.last_effect_amount = drained

	return [
		true,
		", draining [color=cyan]%d[/color] MP" % drained
	]


func calculate_amount(
	caster: CharacterStats,
	target: CharacterStats
) -> int:
	if drain_type == DRAIN_TYPE.PERCENTAGE:
		match drain_basis:
			DRAIN_BASIS.MAX_MP:
				return floori(target.max_mp * drain_percentage / 100.0)
			DRAIN_BASIS.CURRENT_MP:
				return floori(target.current_mp * drain_percentage / 100.0)

	match scaling_stat:
		SCALING_STAT.NONE:
			return drain_amount
		SCALING_STAT.STRENGTH:
			return drain_amount + floori(caster.strength * scaling_precent / 100.0)
		SCALING_STAT.INTELLIGENCE:
			return drain_amount + floori(caster.intelligence * scaling_precent / 100.0)
		SCALING_STAT.VITALITY:
			return drain_amount + floori(caster.vitality * scaling_precent / 100.0)
		SCALING_STAT.DEXTERITY:
			return drain_amount + floori(caster.dexterity * scaling_precent / 100.0)
		SCALING_STAT.FAITH:
			return drain_amount + floori(caster.faith * scaling_precent / 100.0)

	return drain_amount


func get_description(caster: CharacterStats) -> String:
	var target_name: String = "an enemy"

	if targetEffect == TARGETING.CASTER:
		target_name = "your"

	if drain_type == DRAIN_TYPE.PERCENTAGE:
		var mp_type: String = "maximum MP"

		if drain_basis == DRAIN_BASIS.CURRENT_MP:
			mp_type = "current MP"

		if targetEffect == TARGETING.CASTER:
			return "Drain %d%% of your %s" % [
				drain_percentage,
				mp_type
			]

		return "Drain %d%% of the %s of %s" % [
			drain_percentage,
			mp_type,
			target_name
		]

	if targetEffect == TARGETING.CASTER:
		return "Drain %d MP from yourself" % calculate_amount(caster, caster)

	return "Drain %d MP from %s" % [
		calculate_amount(caster, caster),
		target_name
	]


func get_scaling_description(_caster: CharacterStats) -> String:
	var target_name: String = "an enemy"

	if targetEffect == TARGETING.CASTER:
		target_name = "yourself"

	if drain_type == DRAIN_TYPE.PERCENTAGE:
		var mp_type: String = "maximum MP"

		if drain_basis == DRAIN_BASIS.CURRENT_MP:
			mp_type = "current MP"

		if targetEffect == TARGETING.CASTER:
			return "Drain %d%% of your %s" % [
				drain_percentage,
				mp_type
			]

		return "Drain %d%% of the %s of %s" % [
			drain_percentage,
			mp_type,
			target_name
		]

	var base_text: String = "%d + " % drain_amount if drain_amount > 0 else ""

	match scaling_stat:
		SCALING_STAT.NONE:
			return "Drain %d MP from %s" % [drain_amount, target_name]
		SCALING_STAT.STRENGTH:
			return "Drain (%s%d%% STR) MP from %s" % [base_text, scaling_precent, target_name]
		SCALING_STAT.INTELLIGENCE:
			return "Drain (%s%d%% INT) MP from %s" % [base_text, scaling_precent, target_name]
		SCALING_STAT.VITALITY:
			return "Drain (%s%d%% VIT) MP from %s" % [base_text, scaling_precent, target_name]
		SCALING_STAT.DEXTERITY:
			return "Drain (%s%d%% DEX) MP from %s" % [base_text, scaling_precent, target_name]
		SCALING_STAT.FAITH:
			return "Drain (%s%d%% FAI) MP from %s" % [base_text, scaling_precent, target_name]

	return ""
