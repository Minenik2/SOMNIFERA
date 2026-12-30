
extends BaseSpellEffect
class_name DamageSpellEffect

@export var damage_amount: int = 0
@export var scaling_stat: SCALING_STAT = SCALING_STAT.NONE
@export var scaling_precent: int = 100
@export var uses_magic_power: bool = false


func apply_effect(
	caster: CharacterStats,
	reciever: CharacterStats,
	characterIcon: turnIcon,
	_enemy_sprite: enemyIcon,
	_context: SpellContext
) -> Array:
	var currentTarget: CharacterStats = caster

	if targetEffect == TARGETING.RECIEVER:
		currentTarget = reciever

	if currentTarget.is_dead:
		return [false, "[color=red]%s[/color] is dead!" % currentTarget.character_name]

	# Calculate damage
	var damage: int = calculate_amount(caster)

	if uses_magic_power:
		damage += caster.magic_power

	damage = maxi(0, damage)

	# Play damage visual
	# Replace with your own damage animation if needed.
	# characterIcon.show_damage(damage)

	# Apply damage
	#currentTarget.current_hp = maxi(0, currentTarget.current_hp - damage)

	return [
		true,
		", dealing [color=red]%d[/color] damage" % damage,
		damage
	]


func calculate_amount(target: CharacterStats) -> int:
	match scaling_stat:
		SCALING_STAT.NONE:
			return damage_amount
		SCALING_STAT.STRENGTH:
			return damage_amount + floori(target.strength * scaling_precent / 100.0)
		SCALING_STAT.INTELLIGENCE:
			return damage_amount + floori(target.intelligence * scaling_precent / 100.0)
		SCALING_STAT.VITALITY:
			return damage_amount + floori(target.vitality * scaling_precent / 100.0)
		SCALING_STAT.DEXTERITY:
			return damage_amount + floori(target.dexterity * scaling_precent / 100.0)
		SCALING_STAT.FAITH:
			return damage_amount + floori(target.faith * scaling_precent / 100.0)

	return damage_amount


func get_description(caster: CharacterStats) -> String:
	var total_damage: int = calculate_amount(caster)

	if uses_magic_power:
		total_damage += caster.magic_power

	if targetEffect == TARGETING.CASTER:
		return "Deal [color=red]%d[/color] damage to yourself" % total_damage

	return "Deal [color=red]%d[/color] damage to an enemy" % total_damage


func get_scaling_description(caster: CharacterStats) -> String:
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
			return "Deal (%s%.0f%% STR%s) damage to %s" % [
				base_text, scaling_precent, magic_text, target_name
			]
		SCALING_STAT.INTELLIGENCE:
			return "Deal (%s%.0f%% INT%s) damage to %s" % [
				base_text, scaling_precent, magic_text, target_name
			]
		SCALING_STAT.VITALITY:
			return "Deal (%s%.0f%% VIT%s) damage to %s" % [
				base_text, scaling_precent, magic_text, target_name
			]
		SCALING_STAT.DEXTERITY:
			return "Deal (%s%.0f%% DEX%s) damage to %s" % [
				base_text, scaling_precent, magic_text, target_name
			]
		SCALING_STAT.FAITH:
			return "Deal (%s%.0f%% FAI%s) damage to %s" % [
				base_text, scaling_precent, magic_text, target_name
			]

	return ""
