extends BaseSpellEffect
class_name RestoreArithmeticaEffect

@export var restore_amount: int = 0
@export var scaling_stat: SCALING_STAT = SCALING_STAT.NONE
@export var scaling_precent: int = 100

@export_group("Arithmetica Rules")
@export var fail_if_max_arithmetica: bool = true


func apply_effect(
	caster: SpellActor,
	receiver: SpellActor,
	context: SpellContext
) -> Array:
	var currentTarget: SpellActor = pick_target(caster, receiver)
	if currentTarget.is_dead:
		return [false, "[color=green]%s[/color] is dead!" % currentTarget.display_name]
	if fail_if_max_arithmetica and currentTarget.arithmetica == currentTarget.arithmetica_max:
		return [false, "[color=green]%s[/color] is max Arithmetica!" % currentTarget.display_name]

	var restored: int = currentTarget.restore_arithmetica(calculate_amount(caster))
	context.arithmetica_restored += restored
	context.last_effect_amount = restored

	return [true, ", restoring [color=cyan]%d[/color] Arithmetica" % restored]


func calculate_amount(caster: SpellActor) -> int:
	return calculate_scaled(restore_amount, caster, scaling_stat, scaling_precent)


func get_description(caster: SpellActor) -> String:
	if targetEffect == TARGETING.CASTER:
		return "Restore %d Arithmetica for yourself" % calculate_amount(caster)
	return "Restore %d Arithmetica for an ally" % calculate_amount(caster)


func get_scaling_description(caster: SpellActor) -> String:
	var base_text: String = "%d + " % restore_amount if restore_amount > 0 else ""
	var target_name: String = "yourself" if targetEffect == TARGETING.CASTER else "an ally"

	match scaling_stat:
		SCALING_STAT.NONE:
			return "Restore %d Arithmetica for %s" % [restore_amount, target_name]
		SCALING_STAT.STRENGTH:
			return "Restore (%s%d%% STR) Arithmetica for %s" % [base_text, scaling_precent, target_name]
		SCALING_STAT.INTELLIGENCE:
			return "Restore (%s%d%% INT) Arithmetica for %s" % [base_text, scaling_precent, target_name]
		SCALING_STAT.VITALITY:
			return "Restore (%s%d%% VIT) Arithmetica for %s" % [base_text, scaling_precent, target_name]
		SCALING_STAT.DEXTERITY:
			return "Restore (%s%d%% DEX) Arithmetica for %s" % [base_text, scaling_precent, target_name]
		SCALING_STAT.FAITH:
			return "Restore (%s%d%% FAI) Arithmetica for %s" % [base_text, scaling_precent, target_name]
	return ""
