
extends BaseSpellEffect
class_name HealEffect

@export var heal_amount: int = 0
@export var scaling_stat: SCALING_STAT = SCALING_STAT.NONE
@export var scaling_precent: int = 100

@export_group("Healing Rules")
@export var fail_if_max_hp: bool = true

func apply_effect(
	caster: CharacterStats,
	reciever: CharacterStats,
	characterIcon: turnIcon, 
	_enemy_sprite: enemyIcon,
	_context: SpellContext
) -> Array:
	var currentTarget = caster
	
	if targetEffect == TARGETING.RECIEVER:
		currentTarget = reciever
	
	if currentTarget.is_dead:
		return [false, "[color=green]%s[/color] is dead!" % currentTarget.character_name]
	
	if fail_if_max_hp and currentTarget.current_hp == currentTarget.max_hp:
		return [false, "[color=green]%s[/color] is max hp!" % currentTarget.character_name]
	
	# Calculate heal amount
	var heal_amount = calculate_amount(caster)
	#var variation = randf_range(0.8, 1.2)
	#heal_amount *= variation
	heal_amount = int(heal_amount)  # If you want whole numbers
	
	characterIcon.show_heal(heal_amount) # play visual
	#caster.current_mp -= mp_cost mpcost will be the spell not effect that does it
	
	# Clamp healing so it doesn't overheal
	reciever.current_hp = min(reciever.current_hp + heal_amount, reciever.max_hp)
	return [true, ", restoring [color=lime]%d[/color] HP" % heal_amount]

func calculate_amount(target: CharacterStats) -> int:
	match scaling_stat:
		SCALING_STAT.NONE:
			return heal_amount
		SCALING_STAT.STRENGTH:
			return heal_amount + floori(target.strength * scaling_precent / 100.0)
		SCALING_STAT.INTELLIGENCE:
			return heal_amount + floori(target.intelligence * scaling_precent / 100.0)
		SCALING_STAT.VITALITY:
			return heal_amount + floori(target.vitality * scaling_precent / 100.0)
		SCALING_STAT.DEXTERITY:
			return heal_amount + floori(target.dexterity * scaling_precent / 100.0)
		SCALING_STAT.FAITH:
			return heal_amount + floori(target.faith * scaling_precent / 100.0)
	
	return heal_amount
	

func get_description(
	caster: CharacterStats
) -> String:
	
	if targetEffect == TARGETING.CASTER:
		return "Restore %d HP for yourself" % [
			ceili(calculate_amount(caster))
		]

	return "Restore %d HP for an ally" % [
		ceili(calculate_amount(caster))
	]


func get_scaling_description(caster: CharacterStats) -> String:
	var base_text: String = "%d + " % heal_amount if heal_amount > 0 else ""

	match scaling_stat:
		SCALING_STAT.NONE:
			return "Restore %d HP for an ally" % heal_amount
		SCALING_STAT.STRENGTH:
			return "Restore (%s%.0f%% STR) HP for an ally" % [base_text, scaling_precent]
		SCALING_STAT.INTELLIGENCE:
			return "Restore (%s%.0f%% INT) HP for an ally" % [base_text, scaling_precent]
		SCALING_STAT.VITALITY:
			return "Restore (%s%.0f%% VIT) HP for an ally" % [base_text, scaling_precent]
		SCALING_STAT.DEXTERITY:
			return "Restore (%s%.0f%% DEX) HP for an ally" % [base_text, scaling_precent]
		SCALING_STAT.FAITH:
			return "Restore (%s%.0f%% FAI) HP for an ally" % [base_text, scaling_precent]

	return ""
