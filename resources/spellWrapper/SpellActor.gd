extends RefCounted
class_name SpellActor
## Shared combatant view for spell effects.
##
## Hero and Enemy do not share a stats model, so spells work on a SpellActor:
## it snapshots one side of the battle, effects mutate the snapshot, and
## [method sync_to_database] writes the result back to Database (and to the
## source Enemy, when applicable).

enum KIND { HERO, ENEMY }

enum BUFFABLE_STATS {
	attack_power,
	defense,
	max_hp,
	arithmetica_max
}

var kind: int = KIND.HERO
var display_name: String = ""
var source: Resource = null

var max_hp: int = 1
var current_hp: int = 1
var arithmetica: int = 0
var arithmetica_max: int = 0
var attack_power: int = 0
var defense: int = 0
var magic_power: int = 0

var strength: int = 0
var intelligence: int = 0
var vitality: int = 0
var dexterity: int = 0
var faith: int = 0

var active_buffs: Array[StatBuff] = []
var statuses: Array[StatusEffectData] = []


var is_dead: bool:
	get:
		return current_hp <= 0


var character_name: String:
	get:
		return display_name


static func from_hero(hero: Hero) -> SpellActor:
	var actor := SpellActor.new()
	actor.kind = KIND.HERO
	actor.source = hero
	actor.display_name = hero.name if not hero.name.is_empty() else "Hero"
	actor.max_hp = maxi(1, hero.hp)
	actor.current_hp = clampi(Database.player_hp, 0, actor.max_hp)
	actor.arithmetica_max = maxi(0, Database.arithmetica_max)
	actor.arithmetica = clampi(Database.arithmetica, 0, actor.arithmetica_max)
	actor.defense = maxi(0, Database.player_defense)
	return actor


static func from_enemy(enemy: Enemy) -> SpellActor:
	var actor := SpellActor.new()
	actor.kind = KIND.ENEMY
	actor.source = enemy
	actor.display_name = enemy.enemy_name
	actor.max_hp = maxi(1, enemy.max_hp)
	actor.current_hp = clampi(enemy.current_hp, 0, actor.max_hp)
	actor.arithmetica_max = 4
	actor.arithmetica = 4
	actor.attack_power = enemy.attack_power
	return actor


func sync_to_database() -> void:
	if kind == KIND.HERO:
		Database.player_max_hp = max_hp
		Database.player_hp = current_hp
		Database.arithmetica = arithmetica
		Database.arithmetica_max = arithmetica_max
		Database.player_defense = defense
		Database.combat_changed.emit()
	elif kind == KIND.ENEMY and Database.current_enemy == source:
		Database.enemy_max_hp = max_hp
		Database.enemy_hp = current_hp
		Database.enemy_defense = defense
		Database.enemy_intent_damage = attack_power
		if source is Enemy:
			source.current_hp = current_hp
			source.max_hp = max_hp
			source.attack_power = attack_power
		Database.combat_changed.emit()


func get_scaling_value(scaling_stat: int) -> int:
	match scaling_stat:
		BaseSpellEffect.SCALING_STAT.STRENGTH:
			return strength
		BaseSpellEffect.SCALING_STAT.INTELLIGENCE:
			return intelligence
		BaseSpellEffect.SCALING_STAT.VITALITY:
			return vitality
		BaseSpellEffect.SCALING_STAT.DEXTERITY:
			return dexterity
		BaseSpellEffect.SCALING_STAT.FAITH:
			return faith
	return 0


func get_buffed_value(stat: int, base_value: float) -> float:
	var value: float = base_value
	for buff in active_buffs:
		if buff.stat_buff == stat:
			value = buff.apply_to(value)
	return value


func effective_attack_power() -> int:
	return maxi(0, int(get_buffed_value(BUFFABLE_STATS.attack_power, attack_power)))


func effective_defense() -> int:
	return maxi(0, int(get_buffed_value(BUFFABLE_STATS.defense, defense)))


func effective_max_hp() -> int:
	return maxi(1, int(get_buffed_value(BUFFABLE_STATS.max_hp, max_hp)))


func effective_arithmetica_max() -> int:
	return maxi(0, int(get_buffed_value(BUFFABLE_STATS.arithmetica_max, arithmetica_max)))


func take_damage(amount: int) -> int:
	var remaining: int = maxi(0, amount)
	var absorbed: int = mini(defense, remaining)
	defense -= absorbed
	remaining -= absorbed
	current_hp = maxi(0, current_hp - remaining)
	return remaining


func heal(amount: int) -> int:
	var previous: int = current_hp
	current_hp = mini(max_hp, current_hp + maxi(0, amount))
	return current_hp - previous


func restore_arithmetica(amount: int) -> int:
	var previous: int = arithmetica
	arithmetica = mini(arithmetica_max, arithmetica + maxi(0, amount))
	return arithmetica - previous


func drain_arithmetica(amount: int) -> int:
	var previous: int = arithmetica
	arithmetica = maxi(0, arithmetica - maxi(0, amount))
	return previous - arithmetica


func spend_arithmetica(amount: int) -> bool:
	if amount > arithmetica:
		return false
	arithmetica -= amount
	return true


func add_buff(buff: StatBuff) -> void:
	active_buffs.append(buff)


func remove_buff(buff: StatBuff) -> void:
	active_buffs.erase(buff)


func apply_status(status_data: StatusEffectData) -> void:
	statuses.append(status_data)
