extends BaseSpellEffect
class_name BuffEffect

@export var stat_buff: SpellActor.BUFFABLE_STATS = SpellActor.BUFFABLE_STATS.attack_power
@export var buff_amount: float = 0.0
@export var buff_type: StatBuff.BuffType = StatBuff.BuffType.ADD

var applied_buffs: Dictionary = {}


func apply_effect(
	caster: SpellActor,
	receiver: SpellActor,
	_context: SpellContext
) -> Array:
	var target: SpellActor = pick_target(caster, receiver)
	if applied_buffs.has(target):
		return [false, "Target already has this buff"]

	var buff := StatBuff.new(stat_buff, buff_amount, buff_type, false)
	target.add_buff(buff)
	applied_buffs[target] = buff

	return [true, "applied stat buff"]


func remove_buff(target: SpellActor) -> void:
	if not applied_buffs.has(target):
		return
	target.remove_buff(applied_buffs[target])
	applied_buffs.erase(target)


func remove_all_buffs() -> void:
	for target in applied_buffs.keys():
		remove_buff(target)


func get_stat_name() -> String:
	match stat_buff:
		SpellActor.BUFFABLE_STATS.attack_power:
			return "Attack Damage"
		SpellActor.BUFFABLE_STATS.defense:
			return "Defense"
		SpellActor.BUFFABLE_STATS.max_hp:
			return "Max HP"
		SpellActor.BUFFABLE_STATS.arithmetica_max:
			return "Max Arithmetica"
	return "Unknown Stat"


func get_description(_caster: SpellActor) -> String:
	if targetEffect == TARGETING.CASTER:
		return "Increase %s by %s on yourself" % [get_stat_name(), str(buff_amount)]
	return "Increase %s by %s on an ally" % [get_stat_name(), str(buff_amount)]


func get_scaling_description(caster: SpellActor) -> String:
	return get_description(caster)
