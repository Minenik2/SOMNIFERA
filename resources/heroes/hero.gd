extends Resource
class_name Hero

@export var name: String
## Base HP at the current level. Level-up gains are added to this value.
@export_range(0, 9999, 1) var base_hp: int = 30

## Bonus HP from equipment, abilities, or other sources.
@export_range(0, 9999, 1) var additional_hp: int = 0

@export_range(1, 100, 1) var level: int = 1
@export_range(1, 100, 1) var max_level: int = 10

@export var basehp_curve: Curve

## Total HP is always the base HP plus any additional HP.
var hp: int:
	get:
		return base_hp + additional_hp


func level_up() -> int:
	if level >= max_level or basehp_curve == null:
		return 0

	level += 1

	var progress: float = inverse_lerp(1.0, float(max_level), float(level))
	var hp_gain: int = maxi(0, roundi(basehp_curve.sample(progress)))

	base_hp += hp_gain

	return hp_gain
