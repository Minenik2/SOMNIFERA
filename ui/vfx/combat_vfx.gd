extends RefCounted
class_name CombatVFX

const PARTICLE_TEXTURE: Texture2D = preload("res://art/ui/particle.png")

static func spawn_hit_effect(parent: Node, target: Control, hp_damage: int, blocked: int, total_amount: int) -> void:
	if parent == null or target == null or not target.is_inside_tree():
		return

	var center: Vector2 = target.get_global_rect().get_center()
	var fully_blocked: bool = hp_damage <= 0 and blocked > 0

	_play_target_hit_reaction(target, fully_blocked)
	_spawn_slash_vfx(parent, center, fully_blocked)
	_spawn_hit_particles(parent, center, fully_blocked)

	if hp_damage > 0:
		_spawn_damage_number(
			parent,
			center + Vector2(randf_range(-16.0, 16.0), -44.0),
			"-%d" % hp_damage,
			Color(1.0, 0.28, 0.24, 1.0),
			36
		)
		if blocked > 0:
			_spawn_damage_number(
				parent,
				center + Vector2(30.0, -14.0),
				"-%d" % blocked,
				Color(0.45, 0.85, 1.0, 1.0),
				22
			)
	elif blocked > 0:
		_spawn_damage_number(
			parent,
			center + Vector2(randf_range(-12.0, 12.0), -40.0),
			"Blocked %d" % blocked,
			Color(0.45, 0.85, 1.0, 1.0),
			26
		)
	else:
		_spawn_damage_number(
			parent,
			center + Vector2(0.0, -40.0),
			str(total_amount),
			Color(0.85, 0.85, 0.85, 1.0),
			28
		)

static func _play_target_hit_reaction(target: Control, fully_blocked: bool) -> void:
	if target.has_meta(&"_hit_tween"):
		var old_tw: Variant = target.get_meta(&"_hit_tween")
		if old_tw is Tween and old_tw.is_valid():
			old_tw.kill()

	target.pivot_offset = target.size * 0.5
	var flash_color: Color = Color(0.55, 0.88, 1.6, 1.0) if fully_blocked else Color(1.9, 0.35, 0.35, 1.0)
	var recoil_rot: float = deg_to_rad(randf_range(-9.0, 9.0))
	if absf(recoil_rot) < deg_to_rad(3.0):
		recoil_rot = deg_to_rad(6.0)

	target.modulate = flash_color
	var tw: Tween = target.create_tween()
	target.set_meta(&"_hit_tween", tw)
	tw.set_parallel(true)
	tw.tween_property(target, "scale", Vector2(1.14, 0.86), 0.05).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(target, "rotation", recoil_rot, 0.05).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(target, "modulate", Color.WHITE, 0.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	tw.chain().set_parallel(true)
	tw.tween_property(target, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(target, "rotation", 0.0, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

static func _spawn_slash_vfx(parent: Node, center: Vector2, fully_blocked: bool) -> void:
	var slash := Line2D.new()
	slash.z_index = 105
	slash.position = center
	slash.points = PackedVector2Array([Vector2(-52, 0), Vector2(0, 0), Vector2(52, 0)])
	slash.width = 12.0
	slash.begin_cap_mode = Line2D.LINE_CAP_ROUND
	slash.end_cap_mode = Line2D.LINE_CAP_ROUND
	slash.default_color = Color(0.65, 0.92, 1.0, 1.0) if fully_blocked else Color(1.0, 0.9, 0.55, 1.0)

	var width_curve := Curve.new()
	width_curve.add_point(Vector2(0.0, 0.0))
	width_curve.add_point(Vector2(0.5, 1.0))
	width_curve.add_point(Vector2(1.0, 0.0))
	slash.width_curve = width_curve

	var angle_sign: float = -1.0 if randf() < 0.5 else 1.0
	slash.rotation = deg_to_rad(angle_sign * randf_range(28.0, 48.0))
	slash.scale = Vector2(0.45, 0.45)

	parent.add_child(slash)

	var tw: Tween = slash.create_tween()
	tw.set_parallel(true)
	tw.tween_property(slash, "scale", Vector2(1.35, 1.35), 0.18).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(slash, "width", 1.0, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(slash, "modulate:a", 0.0, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(slash.queue_free)

static func _spawn_hit_particles(parent: Node, center: Vector2, fully_blocked: bool) -> void:
	var particles := CPUParticles2D.new()
	particles.z_index = 106
	particles.position = center
	particles.texture = PARTICLE_TEXTURE
	particles.emitting = false
	particles.one_shot = true
	particles.explosiveness = 1.0
	particles.amount = 18
	particles.lifetime = 0.42
	particles.spread = 180.0
	particles.initial_velocity_min = 110.0
	particles.initial_velocity_max = 260.0
	particles.gravity = Vector2(0.0, 340.0)
	particles.scale_amount_min = 1.5
	particles.scale_amount_max = 3.2

	var scale_curve := Curve.new()
	scale_curve.add_point(Vector2(0.0, 1.0))
	scale_curve.add_point(Vector2(1.0, 0.0))
	particles.scale_amount_curve = scale_curve

	particles.color = Color(0.5, 0.85, 1.0, 1.0) if fully_blocked else Color(1.0, 0.42, 0.2, 1.0)

	parent.add_child(particles)
	particles.emitting = true

	var timer: SceneTreeTimer = parent.get_tree().create_timer(particles.lifetime + 0.15)
	timer.timeout.connect(func() -> void:
		if is_instance_valid(particles):
			particles.queue_free()
	)

static func _spawn_damage_number(parent: Node, spawn_pos: Vector2, text_value: String, color: Color, font_size: int) -> void:
	var label := Label.new()
	label.z_index = 110
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.text = text_value
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 8)

	parent.add_child(label)
	label.reset_size()
	label.pivot_offset = label.size * 0.5
	label.position = spawn_pos - label.size * 0.5
	label.scale = Vector2(1.55, 1.55)

	var drift := Vector2(randf_range(-24.0, 24.0), -58.0)
	var tw: Tween = label.create_tween()
	tw.set_parallel(true)
	tw.tween_property(label, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(label, "position", label.position + drift, 0.85).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(label, "modulate:a", 0.0, 0.45).set_delay(0.38).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(label.queue_free)
