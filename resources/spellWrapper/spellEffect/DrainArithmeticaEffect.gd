extends BaseSpellEffect
class_name DrainArithmeticaEffect

enum DRAIN_TYPE { FLAT, PERCENTAGE }
enum DRAIN_BASIS { MAX_ARITHMETICA, CURRENT_ARITHMETICA }

@export var drain_type: DRAIN_TYPE = DRAIN_TYPE.FLAT
@export var drain_basis: DRAIN_BASIS = DRAIN_BASIS.MAX_ARITHMETICA

@export var drain_amount: int = 0
@export_range(0, 100) var drain_percentage: int = 100

@export var scaling_stat: SCALING_STAT = SCALING_STAT.NONE
@export var scaling_precent: int = 100


func apply_effect(
	caster: SpellActor,
	receiver: SpellActor,
	context: SpellContext
) -> Array:
	var currentTarget: SpellActor = pick_target(caster, receiver)
	if currentTarget.is_dead:
		return dead_result(currentTarget)
	if currentTarget.arithmetica <= 0:
		return [false, "[color=red]%s[/color] has no Arithmetica!" % currentTarget.display_name]

	var drained: int = currentTarget.drain_arithmetica(
		maxi(0, calculate_amount(caster, currentTarget))
	)
	context.arithmetica_drained += drained
	context.last_effect_amount = drained

	return [true, ", draining [color=cyan]%d[/color] Arithmetica" % drained]


func calculate_amount(caster: SpellActor, target: SpellActor) -> int:
	if drain_type == DRAIN_TYPE.PERCENTAGE:
		match drain_basis:
			DRAIN_BASIS.MAX_ARITHMETICA:
				return floori(target.arithmetica_max * drain_percentage / 100.0)
			DRAIN_BASIS.CURRENT_ARITHMETICA:
				return floori(target.arithmetica * drain_percentage / 100.0)
	return calculate_scaled(drain_amount, caster, scaling_stat, scaling_precent)


func get_description(caster: SpellActor) -> String:
	var target_name: String = "an enemy"
	if targetEffect == TARGETING.CASTER:
		target_name = "your"

	if drain_type == DRAIN_TYPE.PERCENTAGE:
		var arithmetica_type: String = "maximum Arithmetica"
		if drain_basis == DRAIN_BASIS.CURRENT_ARITHMETICA:
			arithmetica_type = "current Arithmetica"
		if targetEffect == TARGETING.CASTER:
			return "Drain %d%% of your %s" % [drain_percentage, arithmetica_type]
		return "Drain %d%% of the %s of %s" % [drain_percentage, arithmetica_type, target_name]

	if targetEffect == TARGETING.CASTER:
		return "Drain %d Arithmetica from yourself" % calculate_amount(caster, caster)
	return "Drain %d Arithmetica from %s" % [calculate_amount(caster, caster), target_name]


func get_scaling_description(_caster: SpellActor) -> String:
	var target_name: String = "an enemy"
	if targetEffect == TARGETING.CASTER:
		target_name = "yourself"

	if drain_type == DRAIN_TYPE.PERCENTAGE:
		var arithmetica_type: String = "maximum Arithmetica"
		if drain_basis == DRAIN_BASIS.CURRENT_ARITHMETICA:
			arithmetica_type = "current Arithmetica"
		if targetEffect == TARGETING.CASTER:
			return "Drain %d%% of your %s" % [drain_percentage, arithmetica_type]
		return "Drain %d%% of the %s of %s" % [drain_percentage, arithmetica_type, target_name]

	var base_text: String = "%d + " % drain_amount if drain_amount > 0 else ""
	match scaling_stat:
		SCALING_STAT.NONE:
			return "Drain %d Arithmetica from %s" % [drain_amount, target_name]
		SCALING_STAT.STRENGTH:
			return "Drain (%s%d%% STR) Arithmetica from %s" % [base_text, scaling_precent, target_name]
		SCALING_STAT.INTELLIGENCE:
			return "Drain (%s%d%% INT) Arithmetica from %s" % [base_text, scaling_precent, target_name]
		SCALING_STAT.VITALITY:
			return "Drain (%s%d%% VIT) Arithmetica from %s" % [base_text, scaling_precent, target_name]
		SCALING_STAT.DEXTERITY:
			return "Drain (%s%d%% DEX) Arithmetica from %s" % [base_text, scaling_precent, target_name]
		SCALING_STAT.FAITH:
			return "Drain (%s%d%% FAI) Arithmetica from %s" % [base_text, scaling_precent, target_name]
	return ""
