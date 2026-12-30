extends Node

signal combat_changed
signal enemy_damaged(hp_damage: int, blocked: int, total_amount: int)
signal player_damaged(hp_damage: int, blocked: int, total_amount: int)

# Cards
const BASIC_ATTACK = preload("uid://dc7q0hf0m6440")
const GUARD = preload("uid://uzbikcidkwnnh")
const MEND = preload("uid://j7xvg0fn9xuy4")
const HEAVY_BLOW = preload("uid://1ibljh75lxo6q")

# Piles
var playerDrawPile: Array[BaseCardStrategy] = []
var playerDiscardPile: Array[BaseCardStrategy] = []
var playerHandCount: int = 0
var playerMaxHandCount: int = 10

# Combat state
var current_enemy: Enemy
var player_max_hp: int = 30
var player_hp: int = 30
var enemy_max_hp: int = 20
var enemy_hp: int = 20
var player_defense: int = 0
var enemy_defense: int = 0
var arithmetica_max: int = 4
var arithmetica: int = 4
var enemy_intent_damage: int = 4

func _ready():
	build_starter_deck()


func set_enemy(enemy: Enemy) -> void:
	if enemy == null:
		return

	enemy.initialize()
	current_enemy = enemy
	enemy_max_hp = enemy.max_hp
	enemy_hp = enemy.current_hp
	enemy_intent_damage = enemy.attack_power
	enemy_defense = 0
	combat_changed.emit()


func build_starter_deck():
	playerDrawPile = [
		BASIC_ATTACK, BASIC_ATTACK, BASIC_ATTACK, BASIC_ATTACK,
		GUARD, GUARD, GUARD,
		MEND, MEND,
		HEAVY_BLOW,
	]
	playerDiscardPile.clear()
	playerHandCount = 0
	player_hp = player_max_hp
	enemy_hp = enemy_max_hp
	player_defense = 0
	enemy_defense = 0
	arithmetica = arithmetica_max
	shuffle_draw_pile()
	combat_changed.emit()

func shuffle_draw_pile():
	playerDrawPile.shuffle()

func reshuffle_discard_into_draw():
	if playerDiscardPile.is_empty():
		return
	for card in playerDiscardPile:
		playerDrawPile.append(card)
	playerDiscardPile.clear()
	shuffle_draw_pile()
	combat_changed.emit()

func draw_card() -> BaseCardStrategy:
	if playerDrawPile.is_empty():
		reshuffle_discard_into_draw()
	if playerDrawPile.is_empty() or playerHandCount >= playerMaxHandCount:
		return null
	var card: BaseCardStrategy = playerDrawPile.pop_back()
	playerHandCount += 1
	combat_changed.emit()
	return card

func discard_card(card: BaseCardStrategy):
	if card == null:
		return
	playerDiscardPile.append(card)
	if playerHandCount > 0:
		playerHandCount -= 1
	combat_changed.emit()

func can_play(card: BaseCardStrategy) -> bool:
	return card != null and arithmetica >= int(card.arithmetica_cost)

func spend_arithmetica(card: BaseCardStrategy) -> bool:
	if not can_play(card):
		return false
	arithmetica -= int(card.arithmetica_cost)
	combat_changed.emit()
	return true

func apply_damage_to_enemy(amount: int):
	var remaining: int = amount
	var absorbed: int = 0
	if enemy_defense > 0:
		absorbed = min(enemy_defense, remaining)
		enemy_defense -= absorbed
		remaining -= absorbed
	enemy_hp = maxi(0, enemy_hp - remaining)
	enemy_damaged.emit(remaining, absorbed, amount)
	combat_changed.emit()

func apply_damage_to_player(amount: int):
	var remaining: int = amount
	var absorbed: int = 0
	if player_defense > 0:
		absorbed = min(player_defense, remaining)
		player_defense -= absorbed
		remaining -= absorbed
	player_hp = maxi(0, player_hp - remaining)
	player_damaged.emit(remaining, absorbed, amount)
	combat_changed.emit()

func gain_defense(amount: int):
	player_defense += amount
	combat_changed.emit()

func heal_player(amount: int):
	player_hp = mini(player_max_hp, player_hp + amount)
	combat_changed.emit()

func start_turn():
	player_defense = 0
	arithmetica = arithmetica_max
	combat_changed.emit()

func end_turn():
	# Enemy strikes, then the player's defense expires and arithmetica refills.
	apply_damage_to_player(enemy_intent_damage)
	player_defense = 0
	arithmetica = arithmetica_max
	combat_changed.emit()
