extends Resource
class_name Hero

## Base HP at the current level. Level-up gains are added to this value.
@export_range(0, 9999, 1) var base_hp: int = 30

## Bonus HP from equipment, abilities, or other sources.
@export_range(0, 9999, 1) var additional_hp: int = 0

@export_range(1, 100, 1) var level: int = 1
@export_range(1, 100, 1) var max_level: int = 10

## Total HP is always the base HP plus any additional HP.
var hp: int:
	get:
		return base_hp + additional_hp


## Levels the hero up using a curve of HP gains.
##
## The curve's X axis is normalized level progress (0.0 to 1.0), and its
## Y axis is the amount of HP gained on that level-up. The current level
## determines the sample position. Negative curve values are treated as
## zero so leveling up can never remove HP.
##
## Godot curves clamp point values to Curve.max_value (which defaults to
## 1.0). Set max_value to the desired maximum HP gain when authoring the
## curve so HP gains greater than 1 are preserved.
##
## Returns the amount of base HP gained, or 0 if the curve is invalid or
## the hero is already at max level.
func level_up(curve: Curve) -> int:
	if curve == null or curve.get_point_count() == 0 or level >= max_level:
		return 0

	var progress: float = float(level - 1) / maxf(1.0, float(max_level - 1))
	var hp_gain: int = maxi(0, int(round(curve.sample(progress))))
	base_hp += hp_gain
	level += 1
	return hp_gain
