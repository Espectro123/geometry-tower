extends Control

@onready var play_btn = $MarginContainer/VBoxContainer/ButtonsContainer/PlayButton
@onready var upgrades_btn = $MarginContainer/VBoxContainer/ButtonsContainer/UpgradesButton
@onready var options_btn = $MarginContainer/VBoxContainer/ButtonsContainer/OptionsButton
@onready var exit_btn = $MarginContainer/VBoxContainer/ButtonsContainer/ExitButton
@onready var title_label = $MarginContainer/VBoxContainer/TitleContainer/TitleLabel

func _ready():
	# Connect button signals
	play_btn.pressed.connect(_on_play_pressed)
	upgrades_btn.pressed.connect(_on_upgrades_pressed)
	options_btn.pressed.connect(_on_options_pressed)
	exit_btn.pressed.connect(_on_exit_pressed)
	
	# Connect hover effects
	play_btn.mouse_entered.connect(_on_button_hover.bind(play_btn))
	upgrades_btn.mouse_entered.connect(_on_button_hover.bind(upgrades_btn))
	options_btn.mouse_entered.connect(_on_button_hover.bind(options_btn))
	exit_btn.mouse_entered.connect(_on_button_hover.bind(exit_btn))
	
	play_btn.mouse_exited.connect(_on_button_unhover.bind(play_btn))
	upgrades_btn.mouse_exited.connect(_on_button_unhover.bind(upgrades_btn))
	options_btn.mouse_exited.connect(_on_button_unhover.bind(options_btn))
	exit_btn.mouse_exited.connect(_on_button_unhover.bind(exit_btn))
	
	# Style buttons
	style_buttons()
	
	# Animate on next frame to ensure everything is ready
	call_deferred("start_animations")

func start_animations():
	animate_buttons_in()
	animate_title()

func style_buttons():
	# Play button style (Green)
	var play_normal = StyleBoxFlat.new()
	play_normal.bg_color = Color(0.2, 0.6, 0.3, 0.9)
	play_normal.corner_radius_top_left = 10
	play_normal.corner_radius_top_right = 10
	play_normal.corner_radius_bottom_left = 10
	play_normal.corner_radius_bottom_right = 10
	play_normal.border_width_left = 2
	play_normal.border_width_top = 2
	play_normal.border_width_right = 2
	play_normal.border_width_bottom = 2
	play_normal.border_color = Color(0.3, 0.8, 0.4, 1)
	
	var play_hover = play_normal.duplicate()
	play_hover.bg_color = Color(0.25, 0.7, 0.35, 1)
	play_hover.border_color = Color(0.4, 1, 0.5, 1)
	
	var play_pressed = play_normal.duplicate()
	play_pressed.bg_color = Color(0.15, 0.5, 0.25, 1)
	
	play_btn.add_theme_stylebox_override("normal", play_normal)
	play_btn.add_theme_stylebox_override("hover", play_hover)
	play_btn.add_theme_stylebox_override("pressed", play_pressed)
	
	# Upgrades button style (Blue)
	var upgrades_normal = StyleBoxFlat.new()
	upgrades_normal.bg_color = Color(0.2, 0.4, 0.7, 0.9)
	upgrades_normal.corner_radius_top_left = 10
	upgrades_normal.corner_radius_top_right = 10
	upgrades_normal.corner_radius_bottom_left = 10
	upgrades_normal.corner_radius_bottom_right = 10
	upgrades_normal.border_width_left = 2
	upgrades_normal.border_width_top = 2
	upgrades_normal.border_width_right = 2
	upgrades_normal.border_width_bottom = 2
	upgrades_normal.border_color = Color(0.3, 0.6, 1, 1)
	
	var upgrades_hover = upgrades_normal.duplicate()
	upgrades_hover.bg_color = Color(0.25, 0.5, 0.8, 1)
	upgrades_hover.border_color = Color(0.4, 0.7, 1, 1)
	
	var upgrades_pressed = upgrades_normal.duplicate()
	upgrades_pressed.bg_color = Color(0.15, 0.3, 0.6, 1)
	
	upgrades_btn.add_theme_stylebox_override("normal", upgrades_normal)
	upgrades_btn.add_theme_stylebox_override("hover", upgrades_hover)
	upgrades_btn.add_theme_stylebox_override("pressed", upgrades_pressed)
	
	# Options button style (Purple)
	var options_normal = StyleBoxFlat.new()
	options_normal.bg_color = Color(0.5, 0.3, 0.7, 0.9)
	options_normal.corner_radius_top_left = 10
	options_normal.corner_radius_top_right = 10
	options_normal.corner_radius_bottom_left = 10
	options_normal.corner_radius_bottom_right = 10
	options_normal.border_width_left = 2
	options_normal.border_width_top = 2
	options_normal.border_width_right = 2
	options_normal.border_width_bottom = 2
	options_normal.border_color = Color(0.7, 0.4, 1, 1)
	
	var options_hover = options_normal.duplicate()
	options_hover.bg_color = Color(0.6, 0.4, 0.8, 1)
	options_hover.border_color = Color(0.8, 0.5, 1, 1)
	
	var options_pressed = options_normal.duplicate()
	options_pressed.bg_color = Color(0.4, 0.2, 0.6, 1)
	
	options_btn.add_theme_stylebox_override("normal", options_normal)
	options_btn.add_theme_stylebox_override("hover", options_hover)
	options_btn.add_theme_stylebox_override("pressed", options_pressed)
	
	# Exit button style (Red)
	var exit_normal = StyleBoxFlat.new()
	exit_normal.bg_color = Color(0.7, 0.2, 0.2, 0.9)
	exit_normal.corner_radius_top_left = 10
	exit_normal.corner_radius_top_right = 10
	exit_normal.corner_radius_bottom_left = 10
	exit_normal.corner_radius_bottom_right = 10
	exit_normal.border_width_left = 2
	exit_normal.border_width_top = 2
	exit_normal.border_width_right = 2
	exit_normal.border_width_bottom = 2
	exit_normal.border_color = Color(1, 0.3, 0.3, 1)
	
	var exit_hover = exit_normal.duplicate()
	exit_hover.bg_color = Color(0.8, 0.3, 0.3, 1)
	exit_hover.border_color = Color(1, 0.4, 0.4, 1)
	
	var exit_pressed = exit_normal.duplicate()
	exit_pressed.bg_color = Color(0.6, 0.1, 0.1, 1)
	
	exit_btn.add_theme_stylebox_override("normal", exit_normal)
	exit_btn.add_theme_stylebox_override("hover", exit_hover)
	exit_btn.add_theme_stylebox_override("pressed", exit_pressed)

func animate_buttons_in():
	var buttons = [play_btn, upgrades_btn, options_btn, exit_btn]
	
	for i in range(buttons.size()):
		var btn = buttons[i]
		# Set initial state
		btn.modulate.a = 0
		btn.position.x = -50
		
		# Create individual tween for each button
		var delay = i * 0.1
		animate_button_delayed(btn, delay)

func animate_button_delayed(btn: Button, delay: float):
	await get_tree().create_timer(delay).timeout
	
	var tween = create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_BACK)
	
	tween.parallel().tween_property(btn, "modulate:a", 1.0, 0.5)
	tween.parallel().tween_property(btn, "position:x", 0, 0.5)

func animate_title():
	title_label.modulate.a = 0
	title_label.scale = Vector2(0.8, 0.8)
	
	var tween = create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_ELASTIC)
	
	tween.parallel().tween_property(title_label, "modulate:a", 1.0, 0.8)
	tween.parallel().tween_property(title_label, "scale", Vector2(1.0, 1.0), 0.8)
	
	# Start pulse animation after entrance finishes
	tween.finished.connect(pulse_title)

func pulse_title():
	var tween = create_tween()
	tween.set_loops()
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.set_trans(Tween.TRANS_SINE)
	
	tween.tween_property(title_label, "scale", Vector2(1.05, 1.05), 2.0)
	tween.tween_property(title_label, "scale", Vector2(1.0, 1.0), 2.0)

func _on_button_hover(button: Button):
	var tween = create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_BACK)
	tween.tween_property(button, "scale", Vector2(1.05, 1.05), 0.2)

func _on_button_unhover(button: Button):
	var tween = create_tween()
	tween.set_ease(Tween.EASE_IN)
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(button, "scale", Vector2(1.0, 1.0), 0.2)

func _on_play_pressed():
	animate_button_press(play_btn)
	await get_tree().create_timer(0.2).timeout
	get_tree().change_scene_to_file("res://scenes/difficulty_menu.tscn")

func _on_upgrades_pressed():
	animate_button_press(upgrades_btn)
	await get_tree().create_timer(0.2).timeout
	get_tree().change_scene_to_file("res://scenes/persistent_upgrades_menu.tscn")

func _on_options_pressed():
	animate_button_press(options_btn)
	await get_tree().create_timer(0.2).timeout
	get_tree().change_scene_to_file("res://scenes/options_menu.tscn")

func _on_exit_pressed():
	animate_button_press(exit_btn)
	await get_tree().create_timer(0.2).timeout
	get_tree().quit()

func animate_button_press(button: Button):
	var tween = create_tween()
	tween.tween_property(button, "scale", Vector2(0.95, 0.95), 0.1)
	tween.tween_property(button, "scale", Vector2(1.0, 1.0), 0.1)
