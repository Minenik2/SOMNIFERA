extends Node
class_name handFanComponent

@export var hand: Control
@export var max_spread: float = 350.0     # total width the fan may cover
@export var arc_height: float = 30.0      # subtle curve like StS
@export var rotation_strength: float = 10.0
@export var baseline_y: float = 0.0       # cards sit on this Y
@export var arrange_duration: float = 0.25   # tween duration for rearranging
@export var initial_woosh: bool = true       # play initial entry animation

var _active_tweens: Array[Tween] = []

func _ready():
	if hand == null:
		hand = get_parent() as Control

	if initial_woosh:
		_arrange_with_woosh()
	else:
		_arrange_with_tweens()

# ------------------------------------------------------------------
# Fan math: single source of truth, shared by every arrange mode.
# _fan_t() maps a card's index to -1.0 (leftmost) .. 1.0 (rightmost),
# with the centre card(s) at 0.0. Because it is derived from the
# *current* card count, the fan is always centred and symmetric --
# provided _get_active_cards() only returns cards that are still
# in the hand (see AddCardComponent.draw_cards / BattleScene).
# ------------------------------------------------------------------
func _fan_t(index: int, count: int) -> float:
	if count <= 1:
		return 0.0
	var mid: float = float(count - 1) / 2.0
	return (float(index) - mid) / mid

func _fan_spread(count: int, first_card: Control) -> float:
	if count == 0:
		return 0.0
	return min(max_spread, first_card.size.x * count * 0.6)

func _fan_target(index: int, count: int, c: Control, spread: float) -> Vector2:
	var t: float = _fan_t(index, count)
	return Vector2(
		hand.size.x * 0.5 + t * (spread / 2.0) - c.size.x * 0.5,
		baseline_y - abs(t) * arc_height
	)

func _fan_rotation(index: int, count: int) -> float:
	return deg_to_rad(_fan_t(index, count) * rotation_strength)

func _kill_active_tweens() -> void:
	for tw in _active_tweens:
		if tw != null and tw.is_valid():
			tw.kill()
	_active_tweens.clear()

func _track_tween(tw: Tween) -> void:
	_active_tweens.append(tw)
	tw.finished.connect(func() -> void: _active_tweens.erase(tw))

# ------------------------------------------------------------------
# Public: instant arrange (like your original template)
# ------------------------------------------------------------------
func arrange_cards():
	var active_cards := _get_active_cards()
	var count: int = active_cards.size()
	if count == 0:
		return

	var spread: float = _fan_spread(count, active_cards[0])

	for i in range(count):
		var c: Control = active_cards[i] as Control

		c.position = _fan_target(i, count, c, spread)
		c.rotation = _fan_rotation(i, count)
		c.z_as_relative = true
		c.z_index = i + 5

		# reset original states for hover/drag
		c.drag_component._store_original_state()
		c.on_hover_component._store_original_values()

# ------------------------------------------------------------------
# Private: arrange cards with smooth tweens
# ------------------------------------------------------------------
func _arrange_with_tweens():
	var active_cards := _get_active_cards()
	var count: int = active_cards.size()
	if count == 0:
		return

	# A re-arrange must win over any previous one still tweening the
	# same cards, otherwise two tweens fight over position/rotation
	# and the fan can settle off-centre.
	_kill_active_tweens()

	var spread: float = _fan_spread(count, active_cards[0])

	for i in range(count):
		if active_cards[i] == null:
			return
		var c: Control = active_cards[i] as cardUI
		var target_pos: Vector2 = _fan_target(i, count, c, spread)
		var target_rot: float = _fan_rotation(i, count)

		c.z_as_relative = true
		c.z_index = i + 5

		# Tween from wherever the card currently is (do NOT snap back
		# to original_position first -- that value can be stale after
		# a hover/drag), and move position + rotation together.
		var tw = create_tween()
		tw.tween_property(c, "position", target_pos, arrange_duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(c, "rotation", target_rot, arrange_duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		_track_tween(tw)

		# reset original states for hover/drag
		c.original_position = target_pos
		c.original_rotation = target_rot

# ------------------------------------------------------------------
# Private: initial woosh from left
# ------------------------------------------------------------------
func _arrange_with_woosh(speed: float = 4.0, spawn_offset: Vector2 = Vector2(-500, 0)):
	var active_cards := _get_active_cards()
	var count: int = active_cards.size()
	if count == 0:
		return

	_kill_active_tweens()

	var spread: float = _fan_spread(count, active_cards[0])

	for i in range(count):
		var c: Control = active_cards[i] as Control
		var target_pos: Vector2 = _fan_target(i, count, c, spread)
		var target_rot: float = _fan_rotation(i, count)

		c.z_as_relative = true
		c.z_index = i + 5

		# Start from spawn_offset
		c.position = target_pos + spawn_offset
		c.rotation = target_rot

		# Tween the card to target position smoothly
		var tw = create_tween()
		tw.tween_interval(i * 0.05)  # stagger each card
		tw.tween_property(c, "position", target_pos, 1.0 / speed).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(c, "rotation", target_rot, 1.0 / speed).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		_track_tween(tw)

		# When the tween finishes, reset original states
		#c.position = target_pos
		#c.rotation = target_rot
		c.original_position = target_pos
		c.original_scale = Vector2(0.8, 0.8)
		c.original_rotation = target_rot

# ------------------------------------------------------------------
# Private: get all active cards
# ------------------------------------------------------------------
func _get_active_cards() -> Array:
	var active_cards := []
	for card in hand.get_children():
		if card is Control and not card.isPlayed:
			active_cards.append(card)
	return active_cards
