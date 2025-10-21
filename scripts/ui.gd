extends CanvasLayer

signal start_wave_requested()
signal upgrade_health_requested()
signal upgrade_damage_requested()
signal upgrade_fire_rate_requested()
signal upgrade_multi_shot_requested()
signal geometry_continue_requested()

@onready var health_label = $HUD/HealthLabel
@onready var souls_label = $HUD/SoulsLabel
@onready var wave_label = $HUD/WaveLabel

@onready var upgrade_menu = $UpgradeMenu
@onready var upgrade_panel = $UpgradeMenu/Panel
@onready var health_upgrade_btn = $UpgradeMenu/Panel/VBoxContainer/HealthUpgrade
@onready var damage_upgrade_btn = $UpgradeMenu/Panel/VBoxContainer/DamageUpgrade
@onready var fire_rate_upgrade_btn = $UpgradeMenu/Panel/VBoxContainer/FireRateUpgrade
@onready var multi_shot_upgrade_btn = $UpgradeMenu/Panel/VBoxContainer/MultiShotUpgrade
@onready var start_wave_btn = $UpgradeMenu/Panel/VBoxContainer/StartWaveButton

@onready var result_panel = $ResultPanel
@onready var result_label = $ResultPanel/Panel/VBoxContainer/ResultLabel
@onready var souls_earned_label = $ResultPanel/Panel/VBoxContainer/SoulsEarnedLabel
@onready var continue_btn = $ResultPanel/Panel/VBoxContainer/ContinueButton

var is_game_over: bool = false
var show_geometry_next: bool = false

func _ready():
	health_upgrade_btn.pressed.connect(_on_health_upgrade_pressed)
	damage_upgrade_btn.pressed.connect(_on_damage_upgrade_pressed)
	fire_rate_upgrade_btn.pressed.connect(_on_fire_rate_upgrade_pressed)
	multi_shot_upgrade_btn.pressed.connect(_on_multi_shot_upgrade_pressed)
	start_wave_btn.pressed.connect(_on_start_wave_pressed)
	continue_btn.pressed.connect(_on_continue_pressed)
	
	result_panel.hide()
	upgrade_menu.show()
	is_game_over = false
	show_geometry_next = false

func update_health(current: int, maximum: int):
	health_label.text = "Health: %d/%d" % [current, maximum]

func update_souls(souls: int):
	# ISSUE #10 FIX: Removed logging
	souls_label.text = "Souls: %d" % souls

func update_wave(wave: int):
	wave_label.text = "Wave: %d" % wave

func update_upgrade_costs(health_cost: int, damage_cost: int, fire_rate_cost: int, multi_cost: int):
	if GameManager.is_health_maxed():
		health_upgrade_btn.text = "Upgrade Health - MAX"
		health_upgrade_btn.disabled = true
	else:
		health_upgrade_btn.text = "Upgrade Health (+5 HP) - %d Souls" % health_cost
		health_upgrade_btn.disabled = GameManager.total_souls < health_cost
	
	if GameManager.is_damage_maxed():
		damage_upgrade_btn.text = "Upgrade Damage - MAX"
		damage_upgrade_btn.disabled = true
	else:
		damage_upgrade_btn.text = "Upgrade Damage (+1) - %d Souls" % damage_cost
		damage_upgrade_btn.disabled = GameManager.total_souls < damage_cost
	
	if GameManager.is_fire_rate_maxed():
		fire_rate_upgrade_btn.text = "Fire Rate - MAX"
		fire_rate_upgrade_btn.disabled = true
	else:
		fire_rate_upgrade_btn.text = "Fire Rate (+25%%) - %d Souls" % fire_rate_cost
		fire_rate_upgrade_btn.disabled = GameManager.total_souls < fire_rate_cost
	
	if GameManager.is_multi_shot_maxed():
		multi_shot_upgrade_btn.text = "Multi-Shot - MAX"
		multi_shot_upgrade_btn.disabled = true
	else:
		multi_shot_upgrade_btn.text = "Multi-Shot (+1) - %d Souls" % multi_cost
		multi_shot_upgrade_btn.disabled = GameManager.total_souls < multi_cost

func show_upgrade_menu():
	upgrade_menu.show()

func hide_upgrade_menu():
	upgrade_menu.hide()

func show_wave_complete(souls: int, will_show_geometry: bool = false):
	is_game_over = false
	show_geometry_next = will_show_geometry
	result_label.text = "Wave Complete!"
	souls_earned_label.text = "Souls Earned: %d" % souls
	continue_btn.text = "Continue"
	result_panel.show()

func show_game_over(souls: int):
	is_game_over = true
	show_geometry_next = false
	result_label.text = "Game Over!"
	souls_earned_label.text = "Souls Earned (Half): %d" % souls
	continue_btn.text = "Return to Menu"
	result_panel.show()

func _on_health_upgrade_pressed():
	upgrade_health_requested.emit()

func _on_damage_upgrade_pressed():
	upgrade_damage_requested.emit()

func _on_fire_rate_upgrade_pressed():
	upgrade_fire_rate_requested.emit()

func _on_multi_shot_upgrade_pressed():
	upgrade_multi_shot_requested.emit()

func _on_start_wave_pressed():
	start_wave_requested.emit()

func _on_continue_pressed():
	if is_game_over:
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	else:
		result_panel.hide()
		
		if show_geometry_next:
			geometry_continue_requested.emit()
		else:
			upgrade_menu.show()
