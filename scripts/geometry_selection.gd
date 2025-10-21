extends Control

signal geometry_selected(geometry: GeometryData)

var geometry_choices: Array[GeometryData] = []

@onready var choice1_btn = $CenterContainer/Panel/MarginContainer/VBoxContainer/Choice1Button
@onready var choice2_btn = $CenterContainer/Panel/MarginContainer/VBoxContainer/Choice2Button
@onready var choice3_btn = $CenterContainer/Panel/MarginContainer/VBoxContainer/Choice3Button

@onready var choice1_desc = $CenterContainer/Panel/MarginContainer/VBoxContainer/Choice1Description
@onready var choice2_desc = $CenterContainer/Panel/MarginContainer/VBoxContainer/Choice2Description
@onready var choice3_desc = $CenterContainer/Panel/MarginContainer/VBoxContainer/Choice3Description

func _ready():
	choice1_btn.pressed.connect(_on_choice1_pressed)
	choice2_btn.pressed.connect(_on_choice2_pressed)
	choice3_btn.pressed.connect(_on_choice3_pressed)

func setup_choices(choices: Array[GeometryData]):
	geometry_choices = choices
	
	if choices.size() >= 1:
		choice1_btn.text = choices[0].display_name
		choice1_desc.text = choices[0].description
	
	if choices.size() >= 2:
		choice2_btn.text = choices[1].display_name
		choice2_desc.text = choices[1].description
	
	if choices.size() >= 3:
		choice3_btn.text = choices[2].display_name
		choice3_desc.text = choices[2].description

func _on_choice1_pressed():
	if geometry_choices.size() >= 1:
		geometry_selected.emit(geometry_choices[0])

func _on_choice2_pressed():
	if geometry_choices.size() >= 2:
		geometry_selected.emit(geometry_choices[1])

func _on_choice3_pressed():
	if geometry_choices.size() >= 3:
		geometry_selected.emit(geometry_choices[2])
