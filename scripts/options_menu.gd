extends Control

@onready var fullscreen_checkbox = $MarginContainer/VBoxContainer/OptionsPanel/MarginContainer/VBoxContainer/WindowModeSection/FullscreenCheckbox
@onready var options_panel = $MarginContainer/VBoxContainer/OptionsPanel
@onready var back_button = $MarginContainer/VBoxContainer/Footer/BackButton

func _ready():
	# Connect signals
	fullscreen_checkbox.toggled.connect(_on_fullscreen_toggled)
	back_button.pressed.connect(_on_back_pressed)
	
	# Set current fullscreen state
	fullscreen_checkbox.button_pressed = ((DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN) or 
										   (DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN))
	
	# Setup UI
	call_deferred("setup_ui")

func setup_ui():
	style_panel()
	style_button()
	animate_entrance()

func style_panel():
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.15, 0.15, 0.25, 0.95)
	style.corner_radius_top_left = 15
	style.corner_radius_top_right = 15
	style.corner_radius_bottom_left = 15
	style.corner_radius_bottom_right = 15
	style.border_width_left = 3
	style.border_width_top = 3
	style.border_width_right = 3
	style.border_width_bottom = 3
	style.border_color = Color(0.4, 0.4, 0.6, 1)
	options_panel.add_theme_stylebox_override("panel", style)

func style_button():
	var normal = StyleBoxFlat.new()
	normal.bg_color = Color(0.2, 0.4, 0.7, 0.9)
	normal.corner_radius_top_left = 10
	normal.corner_radius_top_right = 10
	normal.corner_radius_bottom_left = 10
	normal.corner_radius_bottom_right = 10
	normal.border_width_left = 2
	normal.border_width_top = 2
	normal.border_width_right = 2
	normal.border_width_bottom = 2
	normal.border_color = Color(0.3, 0.6, 1, 1)
	
	var hover = normal.duplicate()
	hover.bg_color = Color(0.25, 0.5, 0.8, 1)
	
	var pressed = normal.duplicate()
	pressed.bg_color = Color(0.15, 0.3, 0.6, 1)
	
	back_button.add_theme_stylebox_override("normal", normal)
	back_button.add_theme_stylebox_override("hover", hover)
	back_button.add_theme_stylebox_override("pressed", pressed)

func animate_entrance():
	options_panel.modulate.a = 0
	options_panel.position.y = 30
	
	var tween = create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_BACK)
	tween.parallel().tween_property(options_panel, "modulate:a", 1.0, 0.5)
	tween.parallel().tween_property(options_panel, "position:y", 0, 0.5)

func _on_fullscreen_toggled(button_pressed: bool):
	if button_pressed:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)

func _on_back_pressed():
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
