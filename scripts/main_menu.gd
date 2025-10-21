extends Control

@onready var play_btn = $MarginContainer/VBoxContainer/PlayButton
@onready var upgrades_btn = $MarginContainer/VBoxContainer/UpgradesButton
@onready var options_btn = $MarginContainer/VBoxContainer/OptionsButton
@onready var exit_btn = $MarginContainer/VBoxContainer/ExitButton

func _ready():
	play_btn.pressed.connect(_on_play_pressed)
	upgrades_btn.pressed.connect(_on_upgrades_pressed)
	options_btn.pressed.connect(_on_options_pressed)
	exit_btn.pressed.connect(_on_exit_pressed)

func _on_play_pressed():
	get_tree().change_scene_to_file("res://scenes/difficulty_menu.tscn")

func _on_upgrades_pressed():
	get_tree().change_scene_to_file("res://scenes/persistent_upgrades_menu.tscn")

func _on_options_pressed():
	get_tree().change_scene_to_file("res://scenes/options_menu.tscn")

func _on_exit_pressed():
	get_tree().quit()
