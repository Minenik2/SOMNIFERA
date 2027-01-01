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

@export var target_type = TARGETING_TYPE.ALLY
@export var effects: Array[BaseSpellEffect] = []

@export var arithmetica_cost: int = 0
@export var hp_cost: int = 0


func check_cost(caster: SpellActor) -> Array:
	if arithmetica_cost > caster.arithmetica:
		return [false, "Cannot use ability: %s - not enough Arithmetica" % name]

	if hp_cost > caster.current_hp:
		return [false, "Cannot use ability: %s - not enough HP" % name]

	return [true]


func pay_cost(caster: SpellActor) -> void:
	caster.arithmetica = maxi(0, caster.arithmetica - arithmetica_cost)
	caster.current_hp = maxi(0, caster.current_hp - hp_cost)


func cast(caster: SpellActor, receiver: SpellActor) -> Array:
	var cost_check := check_cost(caster)
	if not cost_check[0]:
		return cost_check

	var results: Array = []
	var context: SpellContext = SpellContext.new()

	for effect in effects:
		var result: Array = effect.apply_effect(caster, receiver, context)
		if not result[0]:
			return result
		results.append(result)

	pay_cost(caster)
	caster.sync_to_database()
	receiver.sync_to_database()

	return [true, "used %s" % name, results]


func cast_from_hero(hero: Hero, enemy: Enemy) -> Array:
	return cast(SpellActor.from_hero(hero), SpellActor.from_enemy(enemy))


func cast_from_enemy(enemy: Enemy, hero: Hero) -> Array:
	return cast(SpellActor.from_enemy(enemy), SpellActor.from_hero(hero))


func return_desc_damage(caster: SpellActor) -> String:
	var descriptions: Array[String] = []
	for effect in effects:
		var text: String = effect.get_description(caster)
		if not text.is_empty():
			descriptions.append(text)
	if descriptions.is_empty():
		return ""
	return ". Then ".join(descriptions) + "."


func return_desc_scaling(caster: SpellActor) -> String:
	var descriptions: Array[String] = []
	for effect in effects:
		var text: String = effect.get_scaling_description(caster)
		if not text.is_empty():
			descriptions.append(text)
	if descriptions.is_empty():
		return ""
	return ". Then ".join(descriptions) + "."


func combat_text() -> String:
	return "doing nothing"
