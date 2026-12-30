
extends Resource
class_name spellWrapper

enum TARGETING_TYPE {
	ALLY,
	ENEMY,
	SELFCAST
}

@export var name: String
@export_multiline var description: String
@export var icon: Texture2D

@export var target_type = TARGETING_TYPE.ALLY # Important to know how the player starts the cast
@export var effects: Array[BaseSpellEffect] = []

@export var mp_cost: int = 0
@export var sp_cost: int = 0
@export var hp_cost: int = 0


# --------------------------------------------------
# COST MANAGEMENT
# --------------------------------------------------

func check_cost(caster: CharacterStats) -> Array:
	if mp_cost > caster.current_mp:
		return [false, "Cannot use ability: %s - not enough MP" % name]

	if sp_cost > Database.current_sp:
		return [false, "Cannot use ability: %s - not enough SP" % name]

	if hp_cost > caster.current_hp:
		return [false, "Cannot use ability: %s - not enough HP" % name]

	return [true]


func pay_cost(caster: CharacterStats) -> void:
	caster.current_mp -= mp_cost
	Database.current_sp -= sp_cost
	caster.current_hp -= hp_cost

# --------------------------------------------------
# SPELL EXECUTION
# --------------------------------------------------

func cast(
	caster: CharacterStats,
	receiver: CharacterStats,
	characterIcon: turnIcon,
	enemy_sprite: enemyIcon
) -> Array:

	var cost_check := check_cost(caster)

	if not cost_check[0]:
		return cost_check

	var results: Array = []

	var context: SpellContext = SpellContext.new()

	for effect in effects:
		var result: Array = effect.apply_effect(
			caster,
			receiver,
			characterIcon,
			enemy_sprite,
			context
		)

		if not result[0]:
			return result

		results.append(result)

	pay_cost(caster)

	return [true, "used %s" % name, results]

# --------------------------------------------------
# DESCRIPTION GENERATION
# --------------------------------------------------

func return_desc_damage(caster: CharacterStats) -> String:
	var descriptions: Array[String] = []

	for effect in effects:
		var text: String = effect.get_description(caster)

		if not text.is_empty():
			descriptions.append(text)

	if descriptions.is_empty():
		return ""

	return ". Then ".join(descriptions) + "."


func return_desc_scaling(caster: CharacterStats) -> String:
	var descriptions: Array[String] = []

	for effect in effects:
		var text: String = effect.get_scaling_description(caster)

		if not text.is_empty():
			descriptions.append(text)

	if descriptions.is_empty():
		return ""

	return ". Then ".join(descriptions) + "."


# --------------------------------------------------
# COMBAT TEXT
# --------------------------------------------------

func combat_text() -> String:
	return "doing nothing"
