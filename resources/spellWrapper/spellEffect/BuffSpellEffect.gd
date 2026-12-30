
extends BaseSpellEffect
class_name BuffEffect

@export var stat_buff: CharacterStats.BUFFABLE_STATS = CharacterStats.BUFFABLE_STATS.attack_power
@export var buff_amount: int = 0
@export var buff_type: StatBuff.BuffType = StatBuff.BuffType.ADD

var applied_buffs: Dictionary = {}


func get_buff_amount() -> int:
	return buff_amount


func get_buff_type() -> StatBuff.BuffType:
	return buff_type


func apply_effect(
	caster: CharacterStats,
	target: CharacterStats,
	_characterIcon: turnIcon, _enemy_sprite: enemyIcon, _context: SpellContext
) -> Array:
	
	if targetEffect == TARGETING.CASTER:
		target = caster

	if applied_buffs.has(target):
		return [false, "Target already has this buff"]

	var buff := StatBuff.new(
		stat_buff,
		get_buff_amount(),
		get_buff_type()
	)

	target.add_buff(buff)
	applied_buffs[target] = buff

	return [true, "applied stat buff"]


func remove_buff(target: CharacterStats) -> void:
	if not applied_buffs.has(target):
		return

	target.remove_buff(applied_buffs[target])
	applied_buffs.erase(target)


func remove_all_buffs() -> void:
	for target in applied_buffs.keys():
		remove_buff(target)


func get_stat_name() -> String:
	match stat_buff:
		CharacterStats.BUFFABLE_STATS.attack_power:
			return "Attack Damage"
		CharacterStats.BUFFABLE_STATS.defense:
			return "Defense"
		CharacterStats.BUFFABLE_STATS.max_hp:
			return "Max HP"

	return "Unknown Stat"


func get_description(
	caster: CharacterStats
) -> String:
	if targetEffect == TARGETING.CASTER:
		return "Increase %s by %s on youself" % [
			get_stat_name(),
			str(get_buff_amount())
		]
	else:
		return "Increase %s by %s on an ally" % [
			get_stat_name(),
			str(get_buff_amount())
		]
