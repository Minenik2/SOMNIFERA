extends RefCounted
class_name StatBuff

enum BuffType { ADD, MULTIPLY }

var stat_buff: int = SpellActor.BUFFABLE_STATS.attack_power
var buff_amount: float = 0.0
var buff_type: int = BuffType.ADD
var is_debuff: bool = false


func _init(
	p_stat: int = SpellActor.BUFFABLE_STATS.attack_power,
	p_amount: float = 0.0,
	p_type: int = BuffType.ADD,
	p_is_debuff: bool = false
) -> void:
	stat_buff = p_stat
	buff_amount = p_amount
	buff_type = p_type
	is_debuff = p_is_debuff


func apply_to(base_value: float) -> float:
	if buff_type == BuffType.MULTIPLY:
		return base_value * (1.0 + buff_amount / 100.0)
	return base_value + buff_amount
