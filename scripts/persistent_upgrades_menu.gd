extends Control

@onready var souls_label = $MarginContainer/VBoxContainer/Header/SoulsLabel
@onready var upgrades_container = $MarginContainer/VBoxContainer/ScrollContainer/UpgradesGrid
@onready var reset_button = $MarginContainer/VBoxContainer/Footer/ResetButton
@onready var back_button = $MarginContainer/VBoxContainer/Footer/BackButton

func _ready():
	# Connect signals
	PersistentUpgradeManager.persistent_souls_changed.connect(_on_souls_changed)
	PersistentUpgradeManager.upgrade_purchased.connect(_on_upgrade_purchased)
	
	reset_button.pressed.connect(_on_reset_pressed)
	back_button.pressed.connect(_on_back_pressed)
	
	# Build upgrade UI
	build_upgrade_list()
	
	# Update souls display
	update_souls_display()

func build_upgrade_list():
	# Clear existing buttons
	for child in upgrades_container.get_children():
		child.queue_free()
	
	# Get all upgrades
	var upgrade_ids = PersistentUpgradeManager.get_all_upgrade_ids()
	
	# Create button for each upgrade
	for upgrade_id in upgrade_ids:
		create_upgrade_button(upgrade_id)

func create_upgrade_button(upgrade_id: String):
	var info = PersistentUpgradeManager.get_upgrade_info(upgrade_id)
	if info.is_empty():
		return
	
	# Create container for upgrade
	var upgrade_panel = PanelContainer.new()
	upgrade_panel.custom_minimum_size = Vector2(280, 120)
	
	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_bottom", 10)
	upgrade_panel.add_child(margin)
	
	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 5)
	margin.add_child(vbox)
	
	# Title
	var title_label = Label.new()
	title_label.text = info.get("name", "Unknown")
	title_label.add_theme_font_size_override("font_size", 18)
	vbox.add_child(title_label)
	
	# Description
	var desc_label = Label.new()
	desc_label.text = info.get("description", "")
	desc_label.add_theme_font_size_override("font_size", 12)
	desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(desc_label)
	
	# Level display
	var level_label = Label.new()
	level_label.name = "LevelLabel_" + upgrade_id
	update_level_label(level_label, upgrade_id)
	vbox.add_child(level_label)
	
	# Purchase button
	var button = Button.new()
	button.name = "Button_" + upgrade_id
	button.custom_minimum_size = Vector2(0, 30)
	update_button_text(button, upgrade_id)
	button.pressed.connect(_on_upgrade_button_pressed.bind(upgrade_id))
	vbox.add_child(button)
	
	upgrades_container.add_child(upgrade_panel)

func update_level_label(label: Label, upgrade_id: String):
	var current_level = PersistentUpgradeManager.get_upgrade_level(upgrade_id)
	var info = PersistentUpgradeManager.get_upgrade_info(upgrade_id)
	var max_level = info.get("max_level", 10)
	
	label.text = "Level: %d / %d" % [current_level, max_level]

func update_button_text(button: Button, upgrade_id: String):
	if PersistentUpgradeManager.is_upgrade_maxed(upgrade_id):
		button.text = "MAX LEVEL"
		button.disabled = true
	else:
		var cost = PersistentUpgradeManager.get_upgrade_cost(upgrade_id)
		var can_afford = PersistentUpgradeManager.can_afford_upgrade(upgrade_id)
		button.text = "Upgrade - %d Souls" % cost
		button.disabled = not can_afford

func _on_upgrade_button_pressed(upgrade_id: String):
	if PersistentUpgradeManager.purchase_upgrade(upgrade_id):
		# Upgrade purchased successfully
		update_upgrade_button(upgrade_id)

func update_upgrade_button(upgrade_id: String):
	# Search through all panels to find and update the button for this upgrade
	for panel in upgrades_container.get_children():
		if panel is PanelContainer:
			var btn = panel.find_child("Button_" + upgrade_id, true, false)
			var lbl = panel.find_child("LevelLabel_" + upgrade_id, true, false)
			
			if btn and lbl:
				update_button_text(btn, upgrade_id)
				update_level_label(lbl, upgrade_id)
				break

func _on_upgrade_purchased(upgrade_id: String, new_level: int):
	update_souls_display()

func _on_souls_changed(new_souls: int):
	update_souls_display()
	
	# Update all button states
	for panel in upgrades_container.get_children():
		if panel is PanelContainer:
			for child in panel.find_children("Button_*", "", true, false):
				if child is Button and child.name.begins_with("Button_"):
					var upgrade_id = child.name.replace("Button_", "")
					update_button_text(child, upgrade_id)

func update_souls_display():
	souls_label.text = "Souls: %d" % PersistentUpgradeManager.persistent_souls

func _on_reset_pressed():
	# Confirm reset
	var total_refund = PersistentUpgradeManager.calculate_total_spent_souls()
	if total_refund == 0:
		return  # Nothing to reset
	
	# TODO: Add confirmation dialog in future
	PersistentUpgradeManager.reset_all_upgrades()
	
	# Rebuild UI
	build_upgrade_list()
	update_souls_display()

func _on_back_pressed():
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
