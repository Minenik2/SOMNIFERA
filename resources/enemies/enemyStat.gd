extends Resource
class_name Enemy

@export var enemy_name: String = "Slime"

@export var sprite: CompressedTexture2D

@export_range(1, 100, 1) var level: int = 1
@export_range(1, 100, 1) var max_level: int = 10

@export_group("Base Stats")
@export var base_hp: int = 30
@export var base_atk: int = 5

@export_group("Scaling Curves")
@export var hp_curve: Curve
@export var atk_curve: Curve

var max_hp: int
var current_hp: int
var attack_power: int


func initialize() -> void:
	var progress: float = get_level_progress()

	max_hp = base_hp + sample_curve(hp_curve, progress)
	attack_power = base_atk + sample_curve(atk_curve, progress)

	current_hp = max_hp


func get_level_progress() -> float:
	if max_level <= 1:
		return 0.0

	return clampf(
		float(level - 1) / float(max_level - 1),
		0.0,
		1.0
	)


func sample_curve(curve: Curve, progress: float) -> int:
	if curve == null:
		return 0

	if curve.get_point_count() == 0:
		return 0

	return maxi(0, roundi(curve.sample(progress)))
