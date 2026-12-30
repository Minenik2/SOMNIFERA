extends Resource
class_name BaseSpellEffect

enum TARGETING {
	CASTER,
	RECIEVER
}

enum SCALING_STAT {
	NONE,
	STRENGTH,
	INTELLIGENCE,
	VITALITY,
	DEXTERITY,
	FAITH
}

# Who does this effect target?
@export var targetEffect = TARGETING.CASTER

# Override this in child effects.
func apply_effect(
	_caster: CharacterStats,
	_reciever: CharacterStats,
	_characterIcon: turnIcon, 
	_enemy_sprite: enemyIcon,
	_context: SpellContext
) -> Array:
	return [false, "Effect has no implementation"]


# Override this in child effects.
func get_description(
	_caster: CharacterStats
) -> String:
	return "Do x nothing"


# Override this in child effects.
func get_scaling_description(_caster: CharacterStats) -> String:
	return "Do (50% INT) nothing"
