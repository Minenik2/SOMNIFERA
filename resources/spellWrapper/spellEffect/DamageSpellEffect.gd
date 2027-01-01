extends BaseSpellEffect
class_name DamageSpellEffect

@export var damage_amount: int = 0
@export var scaling_stat: SCALING_STAT = SCALING_STAT.NONE
@export var scaling_precent: int = 100
@export var uses_magic_power: bool = false


func apply_effect(
	caster: SpellActor,
	receiver: SpellActor,
	context: SpellContext
) -> Array:
	var currentTarget: SpellActor = pick_target(caster, receiver)
	if currentTarget.is_dead:
		return dead_result(currentTarget)

	var damage: int = calculate_amount(caster)
	if uses_magic_power:
		damage += caster.magic_power
	damage = maxi(0, damage)

	var actual_damage: int = currentTarget.take_damage(damage)
	context.damage_dealt += actual_damage
	context.last_effect_amount = actual_damage

	return [
		true,
		", dealing [color=red]%d[/color] damage" % actual_damage,
		actual_damage
	]


func calculate_amount(caster: SpellActor) -> int:
	return calculate_scaled(damage_amount, caster, scaling_stat, scaling_precent)


func get_description(caster: SpellActor) -> String:
	var total_damage: int = calculate_amount(caster)
	if uses_magic_power:
		total_damage += caster.magic_power
	if targetEffect == TARGETING.CASTER:
		return "Deal [color=red]%d[/color] damage to yourself" % total_damage
	return "Deal [color=red]%d[/color] damage to an enemy" % total_damage


func get_scaling_description(caster: SpellActor) -> String:
	var base_text: String = "%d + " % damage_amount if damage_amount > 0 else ""
	var magic_text: String = " + Magic Power" if uses_magic_power else ""
	var target_name: String = "an enemy"
	if targetEffect == TARGETING.CASTER:
		target_name = "yourself"

	match scaling_stat:
		SCALING_STAT.NONE:
			return "Deal %d damage%s to %s" % [
				damage_amount + (caster.magic_power if uses_magic_power else 0),
				"",
				target_name
			]
		SCALING_STAT.STRENGTH:
			return "Deal (%s%.0f%% STR%s) damage to %s" % [base_text, scaling_precent, magic_text, target_name]
		SCALING_STAT.INTELLIGENCE:
			return "Deal (%s%.0f%% INT%s) damage to %s" % [base_text, scaling_precent, magic_text, target_name]
		SCALING_STAT.VITALITY:
			return "Deal (%s%.0f%% VIT%s) damage to %s" % [base_text, scaling_precent, magic_text, target_name]
		SCALING_STAT.DEXTERITY:
			return "Deal (%s%.0f%% DEX%s) damage to %s" % [base_text, scaling_precent, magic_text, target_name]
		SCALING_STAT.FAITH:
			return "Deal (%s%.0f%% FAI%s) damage to %s" % [base_text, scaling_precent, magic_text, target_name]
	return ""
