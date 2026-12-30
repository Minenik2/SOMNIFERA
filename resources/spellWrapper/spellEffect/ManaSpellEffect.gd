extends BaseSpellEffect
class_name RestoreMPEffect

@export var restore_amount: int = 0
@export var scaling_stat: SCALING_STAT = SCALING_STAT.NONE
@export var scaling_precent: int = 100

@export_group("Mana Rules")
@export var fail_if_max_mp: bool = true

func apply_effect(
	caster: CharacterStats,
	reciever: CharacterStats,
	_characterIcon: turnIcon,
	_enemy_sprite: enemyIcon,
	_context: SpellContext
) -> Array:
	var currentTarget: CharacterStats = caster

	if targetEffect == TARGETING.RECIEVER:
		currentTarget = reciever

	if currentTarget.is_dead:
		return [false, "[color=green]%s[/color] is dead!" % currentTarget.character_name]

	if fail_if_max_mp and currentTarget.current_mp == currentTarget.max_mp:
		return [false, "[color=green]%s[/color] is max MP!" % currentTarget.character_name]

	var amount: int = calculate_amount(caster)
	var previous_mp: int = currentTarget.current_mp

	currentTarget.current_mp = mini(
		currentTarget.current_mp + amount,
		currentTarget.max_mp
	)

	var restored: int = currentTarget.current_mp - previous_mp

	return [true, ", restoring [color=cyan]%d[/color] MP" % restored]


func calculate_amount(target: CharacterStats) -> int:
	match scaling_stat:
		SCALING_STAT.NONE:
			return restore_amount
		SCALING_STAT.STRENGTH:
			return restore_amount + floori(target.strength * scaling_precent / 100.0)
		SCALING_STAT.INTELLIGENCE:
			return restore_amount + floori(target.intelligence * scaling_precent / 100.0)
		SCALING_STAT.VITALITY:
			return restore_amount + floori(target.vitality * scaling_precent / 100.0)
		SCALING_STAT.DEXTERITY:
			return restore_amount + floori(target.dexterity * scaling_precent / 100.0)
		SCALING_STAT.FAITH:
			return restore_amount + floori(target.faith * scaling_precent / 100.0)

	return restore_amount


func get_description(caster: CharacterStats) -> String:
	if targetEffect == TARGETING.CASTER:
		return "Restore %d MP for yourself" % calculate_amount(caster)

	return "Restore %d MP for an ally" % calculate_amount(caster)


func get_scaling_description(_caster: CharacterStats) -> String:
	var base_text: String = "%d + " % restore_amount if restore_amount > 0 else ""
	var target_name: String = "yourself" if targetEffect == TARGETING.CASTER else "an ally"

	match scaling_stat:
		SCALING_STAT.NONE:
			return "Restore %d MP for %s" % [restore_amount, target_name]
		SCALING_STAT.STRENGTH:
			return "Restore (%s%d%% STR) MP for %s" % [base_text, scaling_precent, target_name]
		SCALING_STAT.INTELLIGENCE:
			return "Restore (%s%d%% INT) MP for %s" % [base_text, scaling_precent, target_name]
		SCALING_STAT.VITALITY:
			return "Restore (%s%d%% VIT) MP for %s" % [base_text, scaling_precent, target_name]
		SCALING_STAT.DEXTERITY:
			return "Restore (%s%d%% DEX) MP for %s" % [base_text, scaling_precent, target_name]
		SCALING_STAT.FAITH:
			return "Restore (%s%d%% FAI) MP for %s" % [base_text, scaling_precent, target_name]

	return ""
