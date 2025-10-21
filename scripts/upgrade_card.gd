extends PanelContainer

var upgrade_id: String = ""
var upgrade_info: Dictionary = {}

signal upgrade_requested(upgrade_id: String)

func _ready():
	# Wait for nodes to be ready
	pass

func setup(id: String):
	upgrade_id = id
	upgrade_info = PersistentUpgradeManager.get_upgrade_info(upgrade_id)
	
	if upgrade_info.is_empty():
		return
	
	# Get node references
	var icon_label = $MarginContainer/VBoxContainer/Header/IconLabel
	var title_label = $MarginContainer/VBoxContainer/Header/TitleLabel
	var level_label = $MarginContainer/VBoxContainer/LevelLabel
	var progress_bar = $MarginContainer/VBoxContainer/ProgressBar
	var upgrade_button = $MarginContainer/VBoxContainer/UpgradeButton
	
	# Connect signals
	upgrade_button.pressed.connect(_on_upgrade_button_pressed)
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	
	# Set icon
	icon_label.text = get_upgrade_icon()
	
	# Set title and color
	title_label.text = upgrade_info.get("name", "Unknown")
	var color = get_upgrade_color()
	title_label.add_theme_color_override("font_color", color)
	
	# Style card border
	var card_style = StyleBoxFlat.new()
	card_style.bg_color = Color(0.15, 0.15, 0.25, 0.95)
	card_style.corner_radius_top_left = 8
	card_style.corner_radius_top_right = 8
	card_style.corner_radius_bottom_left = 8
	card_style.corner_radius_bottom_right = 8
	card_style.border_width_left = 2
	card_style.border_width_top = 2
	card_style.border_width_right = 2
	card_style.border_width_bottom = 2
	card_style.border_color = color
	add_theme_stylebox_override("panel", card_style)
	
	# Style button
	style_button(upgrade_button, color)
	
	# Update display
	update_display()

func get_upgrade_icon() -> String:
	match upgrade_id:
		"fire_rate": return "⚡"
		"max_health": return "❤️"
		"base_damage": return "⚔️"
		"starting_multishot": return "🎯"
		"projectile_size": return "🔵"
		"projectile_speed": return "💨"
		"unlock_homing": return "🧲"
		_: return "💎"

func get_upgrade_color() -> Color:
	match upgrade_id:
		"fire_rate": return Color(1, 0.9, 0.3, 1)
		"max_health": return Color(1, 0.4, 0.4, 1)
		"base_damage": return Color(1, 0.6, 0.2, 1)
		"starting_multishot": return Color(0.5, 1, 0.5, 1)
		"projectile_size": return Color(0.4, 0.7, 1, 1)
		"projectile_speed": return Color(0.7, 0.5, 1, 1)
		"unlock_homing": return Color(1, 0.5, 0.8, 1)
		_: return Color(1, 1, 1, 1)

func style_button(button: Button, color: Color):
	var normal = StyleBoxFlat.new()
	normal.bg_color = Color(color.r * 0.35, color.g * 0.35, color.b * 0.35, 0.9)
	normal.corner_radius_top_left = 6
	normal.corner_radius_top_right = 6
	normal.corner_radius_bottom_left = 6
	normal.corner_radius_bottom_right = 6
	
	var hover = normal.duplicate()
	hover.bg_color = Color(color.r * 0.5, color.g * 0.5, color.b * 0.5, 1)
	
	var pressed = normal.duplicate()
	pressed.bg_color = Color(color.r * 0.25, color.g * 0.25, color.b * 0.25, 1)
	
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)

func update_display():
	var level_label = $MarginContainer/VBoxContainer/LevelLabel
	var progress_bar = $MarginContainer/VBoxContainer/ProgressBar
	var upgrade_button = $MarginContainer/VBoxContainer/UpgradeButton
	
	# Update level label
	var current_level = PersistentUpgradeManager.get_upgrade_level(upgrade_id)
	var max_level = upgrade_info.get("max_level", 10)
	level_label.text = "Lv %d/%d" % [current_level, max_level]
	
	# Update progress bar
	progress_bar.max_value = max_level
	progress_bar.value = current_level
	
	var color = get_upgrade_color()
	var progress_style = StyleBoxFlat.new()
	progress_style.bg_color = color
	progress_bar.add_theme_stylebox_override("fill", progress_style)
	
	# Update button
	if PersistentUpgradeManager.is_upgrade_maxed(upgrade_id):
		upgrade_button.text = "MAX"
		upgrade_button.disabled = true
	else:
		var cost = PersistentUpgradeManager.get_upgrade_cost(upgrade_id)
		var can_afford = PersistentUpgradeManager.can_afford_upgrade(upgrade_id)
		upgrade_button.text = "%d 💎" % cost
		upgrade_button.disabled = not can_afford

func _on_upgrade_button_pressed():
	upgrade_requested.emit(upgrade_id)

func _on_mouse_entered():
	var tween = create_tween()
	tween.tween_property(self, "scale", Vector2(1.05, 1.05), 0.2)

func _on_mouse_exited():
	var tween = create_tween()
	tween.tween_property(self, "scale", Vector2(1.0, 1.0), 0.2)

func flash_purchase():
	var tween = create_tween()
	tween.tween_property(self, "modulate", Color(1.5, 1.5, 1.5, 1), 0.1)
	tween.tween_property(self, "modulate", Color(1, 1, 1, 1), 0.1)
