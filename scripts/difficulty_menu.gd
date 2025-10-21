extends Control

signal difficulty_selected(difficulty: String)

@onready var easy_btn = $MarginContainer/VBoxContainer/EasyButton
@onready var normal_btn = $MarginContainer/VBoxContainer/NormalButton
@onready var hard_btn = $MarginContainer/VBoxContainer/HardButton
@onready var insane_btn = $MarginContainer/VBoxContainer/InsaneButton
@onready var back_btn = $MarginContainer/VBoxContainer/BackButton

func _ready():
	easy_btn.pressed.connect(_on_easy_pressed)
	normal_btn.pressed.connect(_on_normal_pressed)
	hard_btn.pressed.connect(_on_hard_pressed)
	insane_btn.pressed.connect(_on_insane_pressed)
	back_btn.pressed.connect(_on_back_pressed)

func _on_easy_pressed():
	ConfigManager.load_easy_mode()
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func _on_normal_pressed():
	ConfigManager.load_normal_mode()
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func _on_hard_pressed():
	ConfigManager.load_hard_mode()
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func _on_insane_pressed():
	ConfigManager.load_insane_mode()
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func _on_back_pressed():
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
