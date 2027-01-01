extends BaseSpellEffect
class_name HealEffect

@export var heal_amount: int = 0
@export var scaling_stat: SCALING_STAT = SCALING_STAT.NONE
@export var scaling_precent: int = 100

@export_group("Healing Rules")
@export var fail_if_max_hp: bool = true


func apply_effect(
	caster: SpellActor,
	receiver: SpellActor,
	context: SpellContext
) -> Array:
	var currentTarget: SpellActor = pick_target(caster, receiver)
	if currentTarget.is_dead:
		return [false, "[color=green]%s[/color] is dead!" % currentTarget.display_name]
	if fail_if_max_hp and currentTarget.current_hp == currentTarget.max_hp:
		return [false, "[color=green]%s[/color] is max hp!" % currentTarget.display_name]

	var amount: int = calculate_amount(caster)
	var restored: int = currentTarget.heal(amount)
	context.hp_restored += restored
	context.last_effect_amount = restored

	return [true, ", restoring [color=lime]%d[/color] HP" % restored]


func calculate_amount(caster: SpellActor) -> int:
	return calculate_scaled(heal_amount, caster, scaling_stat, scaling_precent)


func get_description(caster: SpellActor) -> String:
	if targetEffect == TARGETING.CASTER:
		return "Restore %d HP for yourself" % calculate_amount(caster)
	return "Restore %d HP for an ally" % calculate_amount(caster)


func get_scaling_description(caster: SpellActor) -> String:
	var base_text: String = "%d + " % heal_amount if heal_amount > 0 else ""
	var target_name: String = "an ally"
	if targetEffect == TARGETING.CASTER:
		target_name = "yourself"

	match scaling_stat:
		SCALING_STAT.NONE:
			return "Restore %d HP for %s" % [heal_amount, target_name]
		SCALING_STAT.STRENGTH:
			return "Restore (%s%.0f%% STR) HP for %s" % [base_text, scaling_precent, target_name]
		SCALING_STAT.INTELLIGENCE:
			return "Restore (%s%.0f%% INT) HP for %s" % [base_text, scaling_precent, target_name]
		SCALING_STAT.VITALITY:
			return "Restore (%s%.0f%% VIT) HP for %s" % [base_text, scaling_precent, target_name]
		SCALING_STAT.DEXTERITY:
			return "Restore (%s%.0f%% DEX) HP for %s" % [base_text, scaling_precent, target_name]
		SCALING_STAT.FAITH:
			return "Restore (%s%.0f%% FAI) HP for %s" % [base_text, scaling_precent, target_name]
	return ""
