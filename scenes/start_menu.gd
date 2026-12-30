extends Control
class_name StartMenu

const BATTLE_SCENE_PATH := "res://scenes/battle_scene.tscn"

@onready var main_menu: Control = $CenterContainer/MainMenu
@onready var start_button: Button = $CenterContainer/MainMenu/ButtonsPanel/ButtonsVBox/StartButton
@onready var settings_button: Button = $CenterContainer/MainMenu/ButtonsPanel/ButtonsVBox/SettingsButton
@onready var quit_button: Button = $CenterContainer/MainMenu/ButtonsPanel/ButtonsVBox/QuitButton

@onready var settings_panel: PanelContainer = $CenterContainer/SettingsPanel
@onready var master_slider: HSlider = $CenterContainer/SettingsPanel/SettingsVBox/MasterRow/MasterSlider
@onready var music_slider: HSlider = $CenterContainer/SettingsPanel/SettingsVBox/MusicRow/MusicSlider
@onready var sfx_slider: HSlider = $CenterContainer/SettingsPanel/SettingsVBox/SfxRow/SfxSlider
@onready var fullscreen_check: CheckButton = $CenterContainer/SettingsPanel/SettingsVBox/FullscreenRow/FullscreenCheck
@onready var back_button: Button = $CenterContainer/SettingsPanel/SettingsVBox/BackButton

func _ready() -> void:
	start_button.pressed.connect(_on_start_pressed)
	settings_button.pressed.connect(_on_settings_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	back_button.pressed.connect(_on_back_pressed)

	_init_slider(master_slider, &"Master")
	_init_slider(music_slider, &"Music")
	_init_slider(sfx_slider, &"SFX")

	var mode := DisplayServer.window_get_mode()
	fullscreen_check.button_pressed = (mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
	fullscreen_check.toggled.connect(_on_fullscreen_toggled)

	settings_panel.visible = false
	main_menu.visible = true
	start_button.grab_focus()

func _unhandled_input(event: InputEvent) -> void:
	if settings_panel.visible and event.is_action_pressed("ui_cancel"):
		_on_back_pressed()
		get_viewport().set_input_as_handled()

func _on_start_pressed() -> void:
	_play_click()
	Database.build_starter_deck()
	get_tree().change_scene_to_file(BATTLE_SCENE_PATH)

func _on_settings_pressed() -> void:
	_play_click()
	main_menu.visible = false
	settings_panel.visible = true
	back_button.grab_focus()

func _on_back_pressed() -> void:
	_play_click()
	settings_panel.visible = false
	main_menu.visible = true
	settings_button.grab_focus()

func _on_quit_pressed() -> void:
	_play_click()
	get_tree().quit()

func _init_slider(slider: HSlider, bus_name: StringName) -> void:
	var bus_idx := AudioServer.get_bus_index(bus_name)
	if bus_idx == -1:
		slider.editable = false
		return
	slider.value = 0.0 if AudioServer.is_bus_mute(bus_idx) else clampf(db_to_linear(AudioServer.get_bus_volume_db(bus_idx)), 0.0, 1.0)
	slider.value_changed.connect(func(value: float) -> void: _set_bus_volume(bus_name, value))

func _set_bus_volume(bus_name: StringName, linear_value: float) -> void:
	var bus_idx := AudioServer.get_bus_index(bus_name)
	if bus_idx == -1:
		return
	var muted := linear_value <= 0.001
	AudioServer.set_bus_mute(bus_idx, muted)
	if not muted:
		AudioServer.set_bus_volume_db(bus_idx, linear_to_db(linear_value))

func _on_fullscreen_toggled(enabled: bool) -> void:
	_play_click()
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if enabled else DisplayServer.WINDOW_MODE_WINDOWED)

func _play_click() -> void:
	if AudioManager != null:
		AudioManager.playHit()
