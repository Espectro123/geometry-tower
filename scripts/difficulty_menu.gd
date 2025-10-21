extends Control

@onready var easy_card = $MarginContainer/VBoxContainer/DifficultyCards/EasyCard
@onready var normal_card = $MarginContainer/VBoxContainer/DifficultyCards/NormalCard
@onready var hard_card = $MarginContainer/VBoxContainer/DifficultyCards/HardCard
@onready var insane_card = $MarginContainer/VBoxContainer/DifficultyCards/InsaneCard
@onready var back_button = $MarginContainer/VBoxContainer/Footer/BackButton

func _ready():
	# Connect difficulty selection buttons
	easy_card.get_node("MarginContainer/VBoxContainer/SelectButton").pressed.connect(_on_easy_selected)
	normal_card.get_node("MarginContainer/VBoxContainer/SelectButton").pressed.connect(_on_normal_selected)
	hard_card.get_node("MarginContainer/VBoxContainer/SelectButton").pressed.connect(_on_hard_selected)
	insane_card.get_node("MarginContainer/VBoxContainer/SelectButton").pressed.connect(_on_insane_selected)
	back_button.pressed.connect(_on_back_pressed)
	
	# Style cards and setup on next frame
	call_deferred("setup_ui")

func setup_ui():
	style_difficulty_cards()
	style_card_buttons()
	setup_card_hover_effects()
	animate_cards_in()

func style_difficulty_cards():
	# Easy card style (Green)
	var easy_style = StyleBoxFlat.new()
	easy_style.bg_color = Color(0.15, 0.3, 0.15, 0.95)
	easy_style.corner_radius_top_left = 15
	easy_style.corner_radius_top_right = 15
	easy_style.corner_radius_bottom_left = 15
	easy_style.corner_radius_bottom_right = 15
	easy_style.border_width_left = 3
	easy_style.border_width_top = 3
	easy_style.border_width_right = 3
	easy_style.border_width_bottom = 3
	easy_style.border_color = Color(0.4, 0.8, 0.4, 1)
	easy_card.add_theme_stylebox_override("panel", easy_style)
	
	# Normal card style (Blue)
	var normal_style = StyleBoxFlat.new()
	normal_style.bg_color = Color(0.15, 0.2, 0.35, 0.95)
	normal_style.corner_radius_top_left = 15
	normal_style.corner_radius_top_right = 15
	normal_style.corner_radius_bottom_left = 15
	normal_style.corner_radius_bottom_right = 15
	normal_style.border_width_left = 3
	normal_style.border_width_top = 3
	normal_style.border_width_right = 3
	normal_style.border_width_bottom = 3
	normal_style.border_color = Color(0.4, 0.6, 1, 1)
	normal_card.add_theme_stylebox_override("panel", normal_style)
	
	# Hard card style (Orange)
	var hard_style = StyleBoxFlat.new()
	hard_style.bg_color = Color(0.35, 0.2, 0.1, 0.95)
	hard_style.corner_radius_top_left = 15
	hard_style.corner_radius_top_right = 15
	hard_style.corner_radius_bottom_left = 15
	hard_style.corner_radius_bottom_right = 15
	hard_style.border_width_left = 3
	hard_style.border_width_top = 3
	hard_style.border_width_right = 3
	hard_style.border_width_bottom = 3
	hard_style.border_color = Color(1, 0.6, 0.2, 1)
	hard_card.add_theme_stylebox_override("panel", hard_style)
	
	# Insane card style (Red)
	var insane_style = StyleBoxFlat.new()
	insane_style.bg_color = Color(0.35, 0.1, 0.1, 0.95)
	insane_style.corner_radius_top_left = 15
	insane_style.corner_radius_top_right = 15
	insane_style.corner_radius_bottom_left = 15
	insane_style.corner_radius_bottom_right = 15
	insane_style.border_width_left = 3
	insane_style.border_width_top = 3
	insane_style.border_width_right = 3
	insane_style.border_width_bottom = 3
	insane_style.border_color = Color(1, 0.3, 0.3, 1)
	insane_card.add_theme_stylebox_override("panel", insane_style)

func style_card_buttons():
	var cards = [easy_card, normal_card, hard_card, insane_card]
	var colors = [
		Color(0.3, 0.7, 0.3),  # Green
		Color(0.3, 0.5, 0.8),  # Blue
		Color(0.8, 0.5, 0.2),  # Orange
		Color(0.8, 0.2, 0.2)   # Red
	]
	
	for i in range(cards.size()):
		var button = cards[i].get_node("MarginContainer/VBoxContainer/SelectButton")
		var style = StyleBoxFlat.new()
		style.bg_color = colors[i]
		style.corner_radius_top_left = 8
		style.corner_radius_top_right = 8
		style.corner_radius_bottom_left = 8
		style.corner_radius_bottom_right = 8
		button.add_theme_stylebox_override("normal", style)
		button.add_theme_stylebox_override("hover", style)
		button.add_theme_stylebox_override("pressed", style)

func animate_cards_in():
	var cards = [easy_card, normal_card, hard_card, insane_card]
	
	for i in range(cards.size()):
		var card = cards[i]
		# Set initial state
		card.modulate.a = 0
		card.position.y = 50
		
		# Animate with delay
		animate_card_delayed(card, i * 0.15)

func animate_card_delayed(card: PanelContainer, delay: float):
	await get_tree().create_timer(delay).timeout
	
	var tween = create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_BACK)
	
	tween.parallel().tween_property(card, "modulate:a", 1.0, 0.6)
	tween.parallel().tween_property(card, "position:y", 0, 0.6)

func setup_card_hover_effects():
	var cards = [easy_card, normal_card, hard_card, insane_card]
	
	for card in cards:
		card.mouse_entered.connect(_on_card_hover.bind(card))
		card.mouse_exited.connect(_on_card_unhover.bind(card))

func _on_card_hover(card: PanelContainer):
	var tween = create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_BACK)
	tween.parallel().tween_property(card, "scale", Vector2(1.05, 1.05), 0.3)
	tween.parallel().tween_property(card, "position:y", -10, 0.3)

func _on_card_unhover(card: PanelContainer):
	var tween = create_tween()
	tween.set_ease(Tween.EASE_IN)
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.parallel().tween_property(card, "scale", Vector2(1.0, 1.0), 0.3)
	tween.parallel().tween_property(card, "position:y", 0, 0.3)

func _on_easy_selected():
	animate_card_select(easy_card)
	ConfigManager.load_configuration("res://data/config/easy_mode.json")
	await get_tree().create_timer(0.3).timeout
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func _on_normal_selected():
	animate_card_select(normal_card)
	ConfigManager.load_configuration("res://data/config/game_config.json")
	await get_tree().create_timer(0.3).timeout
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func _on_hard_selected():
	animate_card_select(hard_card)
	ConfigManager.load_configuration("res://data/config/hard_mode.json")
	await get_tree().create_timer(0.3).timeout
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func _on_insane_selected():
	animate_card_select(insane_card)
	ConfigManager.load_configuration("res://data/config/insane_mode.json")
	await get_tree().create_timer(0.3).timeout
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func _on_back_pressed():
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func animate_card_select(card: PanelContainer):
	var tween = create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_ELASTIC)
	tween.tween_property(card, "scale", Vector2(1.1, 1.1), 0.3)
	
	# Flash effect
	var flash_tween = create_tween()
	flash_tween.tween_property(card, "modulate", Color(1.5, 1.5, 1.5, 1), 0.15)
	flash_tween.tween_property(card, "modulate", Color(1, 1, 1, 1), 0.15)
