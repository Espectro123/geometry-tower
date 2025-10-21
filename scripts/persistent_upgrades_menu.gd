extends Control

@onready var souls_label = $MarginContainer/VBoxContainer/Header/SoulsPanel/MarginContainer/SoulsLabel
@onready var souls_panel = $MarginContainer/VBoxContainer/Header/SoulsPanel
@onready var basic_tab_button = $MarginContainer/VBoxContainer/TabButtons/BasicTab
@onready var projectiles_tab_button = $MarginContainer/VBoxContainer/TabButtons/ProjectilesTab
@onready var basic_panel = $MarginContainer/VBoxContainer/ContentContainer/BasicUpgradesPanel
@onready var projectiles_panel = $MarginContainer/VBoxContainer/ContentContainer/ProjectilesPanel
@onready var reset_button = $MarginContainer/VBoxContainer/Footer/ResetButton
@onready var back_button = $MarginContainer/VBoxContainer/Footer/BackButton

const UPGRADE_CARD_SCENE = preload("res://scenes/upgrade_card.tscn")

var upgrade_cards: Dictionary = {}
var current_tab: String = "basic"

# Define which upgrades go in which tab
var basic_upgrades = ["fire_rate", "max_health", "base_damage", "starting_multishot"]
var projectile_upgrades = ["projectile_size", "projectile_speed", "unlock_homing"]

func _ready():
	# Connect signals
	PersistentUpgradeManager.persistent_souls_changed.connect(_on_souls_changed)
	PersistentUpgradeManager.upgrade_purchased.connect(_on_upgrade_purchased)
	
	reset_button.pressed.connect(_on_reset_pressed)
	back_button.pressed.connect(_on_back_pressed)
	basic_tab_button.pressed.connect(_on_basic_tab_pressed)
	projectiles_tab_button.pressed.connect(_on_projectiles_tab_pressed)
	
	# Setup UI
	style_buttons()
	style_souls_panel()
	build_upgrade_cards()
	update_souls_display()
	switch_to_tab("basic")
	animate_entrance()

func style_buttons():
	# Reset button style (Orange/Warning)
	var reset_normal = StyleBoxFlat.new()
	reset_normal.bg_color = Color(0.8, 0.4, 0.1, 0.9)
	reset_normal.corner_radius_top_left = 10
	reset_normal.corner_radius_top_right = 10
	reset_normal.corner_radius_bottom_left = 10
	reset_normal.corner_radius_bottom_right = 10
	reset_normal.border_width_left = 2
	reset_normal.border_width_top = 2
	reset_normal.border_width_right = 2
	reset_normal.border_width_bottom = 2
	reset_normal.border_color = Color(1, 0.6, 0.2, 1)
	
	var reset_hover = reset_normal.duplicate()
	reset_hover.bg_color = Color(0.9, 0.5, 0.2, 1)
	
	var reset_pressed = reset_normal.duplicate()
	reset_pressed.bg_color = Color(0.7, 0.3, 0.05, 1)
	
	reset_button.add_theme_stylebox_override("normal", reset_normal)
	reset_button.add_theme_stylebox_override("hover", reset_hover)
	reset_button.add_theme_stylebox_override("pressed", reset_pressed)
	
	# Back button style (Blue)
	var back_normal = StyleBoxFlat.new()
	back_normal.bg_color = Color(0.2, 0.4, 0.7, 0.9)
	back_normal.corner_radius_top_left = 10
	back_normal.corner_radius_top_right = 10
	back_normal.corner_radius_bottom_left = 10
	back_normal.corner_radius_bottom_right = 10
	back_normal.border_width_left = 2
	back_normal.border_width_top = 2
	back_normal.border_width_right = 2
	back_normal.border_width_bottom = 2
	back_normal.border_color = Color(0.3, 0.6, 1, 1)
	
	var back_hover = back_normal.duplicate()
	back_hover.bg_color = Color(0.25, 0.5, 0.8, 1)
	
	var back_pressed = back_normal.duplicate()
	back_pressed.bg_color = Color(0.15, 0.3, 0.6, 1)
	
	back_button.add_theme_stylebox_override("normal", back_normal)
	back_button.add_theme_stylebox_override("hover", back_hover)
	back_button.add_theme_stylebox_override("pressed", back_pressed)

func style_souls_panel():
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.2, 0.15, 0.3, 0.95)
	style.corner_radius_top_left = 12
	style.corner_radius_top_right = 12
	style.corner_radius_bottom_left = 12
	style.corner_radius_bottom_right = 12
	style.border_width_left = 3
	style.border_width_top = 3
	style.border_width_right = 3
	style.border_width_bottom = 3
	style.border_color = Color(1, 0.9, 0.5, 1)
	souls_panel.add_theme_stylebox_override("panel", style)

func animate_entrance():
	# Animate souls panel
	souls_panel.modulate.a = 0
	souls_panel.scale = Vector2(0.8, 0.8)
	
	var tween = create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_BACK)
	tween.parallel().tween_property(souls_panel, "modulate:a", 1.0, 0.5)
	tween.parallel().tween_property(souls_panel, "scale", Vector2(1.0, 1.0), 0.5)

func _on_basic_tab_pressed():
	switch_to_tab("basic")

func _on_projectiles_tab_pressed():
	switch_to_tab("projectiles")

func switch_to_tab(tab_name: String):
	current_tab = tab_name
	
	# Hide all panels
	basic_panel.visible = false
	projectiles_panel.visible = false
	
	# Show selected panel
	if tab_name == "basic":
		basic_panel.visible = true
	else:
		projectiles_panel.visible = true
	
	# Update tab button styles
	update_tab_button_styles()

func update_tab_button_styles():
	# Active tab style
	var active_style = StyleBoxFlat.new()
	active_style.bg_color = Color(0.25, 0.35, 0.55, 1)
	active_style.corner_radius_top_left = 10
	active_style.corner_radius_top_right = 10
	active_style.border_width_left = 2
	active_style.border_width_top = 2
	active_style.border_width_right = 2
	active_style.border_color = Color(0.4, 0.6, 1, 1)
	
	# Inactive tab style
	var inactive_style = StyleBoxFlat.new()
	inactive_style.bg_color = Color(0.15, 0.2, 0.3, 0.8)
	inactive_style.corner_radius_top_left = 10
	inactive_style.corner_radius_top_right = 10
	inactive_style.border_width_left = 2
	inactive_style.border_width_top = 2
	inactive_style.border_width_right = 2
	inactive_style.border_color = Color(0.25, 0.35, 0.5, 1)
	
	var inactive_hover = inactive_style.duplicate()
	inactive_hover.bg_color = Color(0.2, 0.25, 0.4, 0.9)
	
	# Apply to basic tab
	if current_tab == "basic":
		basic_tab_button.add_theme_stylebox_override("normal", active_style)
		basic_tab_button.add_theme_stylebox_override("hover", active_style)
		basic_tab_button.add_theme_stylebox_override("pressed", active_style)
	else:
		basic_tab_button.add_theme_stylebox_override("normal", inactive_style)
		basic_tab_button.add_theme_stylebox_override("hover", inactive_hover)
		basic_tab_button.add_theme_stylebox_override("pressed", inactive_style)
	
	# Apply to projectiles tab
	if current_tab == "projectiles":
		projectiles_tab_button.add_theme_stylebox_override("normal", active_style)
		projectiles_tab_button.add_theme_stylebox_override("hover", active_style)
		projectiles_tab_button.add_theme_stylebox_override("pressed", active_style)
	else:
		projectiles_tab_button.add_theme_stylebox_override("normal", inactive_style)
		projectiles_tab_button.add_theme_stylebox_override("hover", inactive_hover)
		projectiles_tab_button.add_theme_stylebox_override("pressed", inactive_style)

func build_upgrade_cards():
	# Build basic upgrades (2x2 grid)
	var basic_top = basic_panel.get_node("TopRow")
	var basic_bottom = basic_panel.get_node("BottomRow")
	
	for i in range(basic_upgrades.size()):
		var upgrade_id = basic_upgrades[i]
		var parent = basic_top if i < 2 else basic_bottom
		create_upgrade_card(upgrade_id, parent, i)
	
	# Build projectile upgrades (all in one row, centered)
	var projectile_row = projectiles_panel.get_node("Row")
	
	for i in range(projectile_upgrades.size()):
		var upgrade_id = projectile_upgrades[i]
		create_upgrade_card(upgrade_id, projectile_row, i + basic_upgrades.size())

func create_upgrade_card(upgrade_id: String, parent: HBoxContainer, index: int):
	# Instantiate the UpgradeCard scene
	var card = UPGRADE_CARD_SCENE.instantiate()
	card.setup(upgrade_id)
	card.upgrade_requested.connect(_on_upgrade_requested)
	
	parent.add_child(card)
	upgrade_cards[upgrade_id] = card
	
	# Fade in animation
	card.modulate.a = 0
	var delay = index * 0.08
	await get_tree().create_timer(delay).timeout
	var tween = create_tween()
	tween.tween_property(card, "modulate:a", 1.0, 0.4)

func _on_upgrade_requested(upgrade_id: String):
	if PersistentUpgradeManager.purchase_upgrade(upgrade_id):
		if upgrade_cards.has(upgrade_id):
			var card = upgrade_cards[upgrade_id]
			card.update_display()
			card.flash_purchase()

func _on_upgrade_purchased(upgrade_id: String, new_level: int):
	update_souls_display()

func _on_souls_changed(new_souls: int):
	update_souls_display()
	
	# Update all card button states
	for card in upgrade_cards.values():
		card.update_display()

func update_souls_display():
	souls_label.text = "💎 Souls: %d" % PersistentUpgradeManager.persistent_souls

func _on_reset_pressed():
	var total_refund = PersistentUpgradeManager.calculate_total_spent_souls()
	if total_refund == 0:
		return
	
	PersistentUpgradeManager.reset_all_upgrades()
	
	# Update all cards
	for card in upgrade_cards.values():
		card.update_display()
	
	update_souls_display()

func _on_back_pressed():
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
