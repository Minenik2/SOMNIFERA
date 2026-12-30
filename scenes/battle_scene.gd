extends Control
class_name BattleScene

@onready var canvas_layer: CanvasLayer = $CanvasLayer
@onready var add_card_component: AddCardComponent = $CanvasLayer/DeckNHand/hand/addCardComponent
@onready var hand_holder: Control = $CanvasLayer/DeckNHand/hand/HandHolder
@onready var player_sprite: TextureRect = $CanvasLayer/HBoxContainer/playerCon/TextureRect
@onready var enemy_sprite: TextureRect = $CanvasLayer/HBoxContainer/enemyCon/TextureRect
@onready var enemy_name_label: Label = $CanvasLayer/HBoxContainer/enemyCon/name
@onready var enemy_loader: EnemyLoader = $EnemyLoader
@onready var player_hp_bar: TextureProgressBar = $CanvasLayer/HBoxContainer/playerCon/playerHPRow/playerHP
@onready var player_hp_label: Label = $CanvasLayer/HBoxContainer/playerCon/playerHPRow/playerHP/HPLabel
@onready var enemy_hp_bar: TextureProgressBar = $CanvasLayer/HBoxContainer/enemyCon/enemyHPRow/enemyHP
@onready var enemy_hp_label: Label = $CanvasLayer/HBoxContainer/enemyCon/enemyHPRow/enemyHP/HPLabel
@onready var cost_label: Label = $CanvasLayer/arithmeticaCost/costLabel
@onready var draw_count_label: Label = $CanvasLayer/DeckNHand/PanelContainer/VBoxContainer/HBoxContainer/deckVbox/Label
@onready var hand_count_label: Label = $CanvasLayer/DeckNHand/PanelContainer/VBoxContainer/HBoxContainer/handvbox/Label
@onready var player_defense_box: HBoxContainer = $CanvasLayer/HBoxContainer/playerCon/playerHPRow/playerDefense
@onready var player_defense_label: Label = $CanvasLayer/HBoxContainer/playerCon/playerHPRow/playerDefense/label
@onready var enemy_defense_box: HBoxContainer = $CanvasLayer/HBoxContainer/enemyCon/enemyHPRow/enemyDefense
@onready var enemy_defense_label: Label = $CanvasLayer/HBoxContainer/enemyCon/enemyHPRow/enemyDefense/label
@onready var enemy_intent_label: Label = $CanvasLayer/HBoxContainer/enemyCon/enemyIntent/label
@onready var end_turn_button: Button = $CanvasLayer/DeckNHand/PanelContainer/VBoxContainer/EndTurnButton

func _ready():
	enemy_loader.load_enemy()
	Database.combat_changed.connect(refresh_ui)
	Database.enemy_damaged.connect(_on_enemy_damaged)
	Database.player_damaged.connect(_on_player_damaged)
	end_turn_button.pressed.connect(_on_end_turn)
	refresh_ui()

func _on_enemy_damaged(hp_damage: int, blocked: int, total_amount: int):
	if total_amount > 0:
		AudioManager.play_attack()
	CombatVFX.spawn_hit_effect(canvas_layer, enemy_sprite, hp_damage, blocked, total_amount)

func _on_player_damaged(hp_damage: int, blocked: int, total_amount: int):
	if total_amount > 0:
		AudioManager.play_attack()
	CombatVFX.spawn_hit_effect(canvas_layer, player_sprite, hp_damage, blocked, total_amount)

func refresh_ui():
	if Database.current_enemy != null:
		enemy_sprite.texture = Database.current_enemy.sprite
		enemy_name_label.text = Database.current_enemy.enemy_name

	player_hp_bar.max_value = Database.player_max_hp
	player_hp_bar.value = Database.player_hp
	player_hp_label.text = "%d / %d" % [Database.player_hp, Database.player_max_hp]
	enemy_hp_bar.max_value = Database.enemy_max_hp
	enemy_hp_bar.value = Database.enemy_hp
	enemy_hp_label.text = "%d / %d" % [Database.enemy_hp, Database.enemy_max_hp]
	cost_label.text = "%d / %d" % [Database.arithmetica, Database.arithmetica_max]
	draw_count_label.text = str(Database.playerDrawPile.size())
	hand_count_label.text = "%d/%d" % [Database.playerHandCount, Database.playerMaxHandCount]
	player_defense_box.modulate.a = 1.0 if Database.player_defense > 0 else 0.0
	player_defense_label.text = str(Database.player_defense)
	enemy_defense_box.modulate.a = 1.0 if Database.enemy_defense > 0 else 0.0
	enemy_defense_label.text = str(Database.enemy_defense)
	enemy_intent_label.text = str(Database.enemy_intent_damage)

func _on_end_turn():
	# Discard the remaining hand, let the enemy strike, then draw 5.
	# Detach each card from HandHolder *before* queue_free(): queue_free()
	# only deletes at the end of the frame, so the just-drawn cards would
	# otherwise be fanned together with the discarded ones (a 10-card
	# fan) and, once those are freed, sit in the rightmost 5 slots --
	# off-centre and asymmetric.
	for child in hand_holder.get_children():
		if child is cardUI and not child.isPlayed:
			Database.discard_card(child.currentCard)
			hand_holder.remove_child(child)
			child.queue_free()
	Database.end_turn()
	add_card_component.draw_cards(5)
	refresh_ui()
