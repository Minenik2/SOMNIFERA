extends CanvasLayer
class_name ExploreHUD

const PORTRAIT_TEXTURE := preload("uid://uflvrnipud38")

var _sanity_label: Label
var _currency_label: Label
var _hp_bar: ProgressBar
var _hp_label: Label
var _deck_label: Label


func _ready() -> void:
	_build_top_left()
	_build_top_right()
	_build_bottom_left()
	_build_bottom_right()
	Database.combat_changed.connect(refresh)
	refresh()


func _panel() -> PanelContainer:
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.05, 0.04, 0.08, 0.72)
	style.corner_radius_top_left = 8
	style.corner_radius_top_right = 8
	style.corner_radius_bottom_left = 8
	style.corner_radius_bottom_right = 8
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	panel.add_theme_stylebox_override("panel", style)
	return panel


func _label(text: String, font_size: int, color: Color = Color(0.95, 0.9, 0.75)) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


func _portrait(dimmed: bool) -> TextureRect:
	var rect := TextureRect.new()
	rect.texture = PORTRAIT_TEXTURE
	rect.custom_minimum_size = Vector2(44, 44)
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	rect.clip_contents = true
	if dimmed:
		rect.modulate = Color(0.35, 0.35, 0.4, 0.6)
	return rect


func _build_top_left() -> void:
	var panel := _panel()
	panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
	panel.position = Vector2(12, 12)
	add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	panel.add_child(vbox)

	var portraits := HBoxContainer.new()
	portraits.add_theme_constant_override("separation", 6)
	for i in range(4):
		portraits.add_child(_portrait(i > 0))
	vbox.add_child(portraits)

	vbox.add_child(_label("2-13 Whispers of the Immortal", 20))
	vbox.add_child(_label("Reach the boss hex before the fog closes in.", 13, Color(0.8, 0.75, 0.65)))


func _build_top_right() -> void:
	var panel := _panel()
	panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	panel.position = Vector2(-212, 12)
	panel.custom_minimum_size = Vector2(200, 0)
	add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 4)
	panel.add_child(vbox)

	_sanity_label = _label("Sanity 100%", 14)
	_currency_label = _label("Keys 0", 14)
	vbox.add_child(_sanity_label)
	vbox.add_child(_currency_label)

	var settings := Button.new()
	settings.text = "Settings"
	settings.pressed.connect(func() -> void: print("TODO: open settings"))
	vbox.add_child(settings)


func _build_bottom_left() -> void:
	var panel := _panel()
	panel.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	panel.position = Vector2(12, -84)
	add_child(panel)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 10)
	panel.add_child(hbox)
	hbox.add_child(_portrait(false))

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 4)
	hbox.add_child(vbox)
	_hp_bar = ProgressBar.new()
	_hp_bar.custom_minimum_size = Vector2(180, 18)
	_hp_bar.show_percentage = false
	vbox.add_child(_hp_bar)
	_hp_label = _label("30 / 30", 14)
	vbox.add_child(_hp_label)


func _build_bottom_right() -> void:
	var panel := _panel()
	panel.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	panel.position = Vector2(-160, -64)
	panel.custom_minimum_size = Vector2(148, 0)
	add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 4)
	panel.add_child(vbox)
	vbox.add_child(_label("Deck", 14))
	_deck_label = _label("10 cards", 14)
	vbox.add_child(_deck_label)


func refresh() -> void:
	_sanity_label.text = "Sanity 100%"
	_currency_label.text = "Keys 0"
	_hp_bar.max_value = maxi(1, Database.player_max_hp)
	_hp_bar.value = clampi(Database.player_hp, 0, Database.player_max_hp)
	_hp_label.text = "%d / %d" % [Database.player_hp, Database.player_max_hp]
	_deck_label.text = "%d cards" % (Database.playerDrawPile.size() + Database.playerDiscardPile.size())
