extends Control

@onready var master_slider = $MarginContainer/VBoxContainer/MasterVolume/HSlider
@onready var master_value_label = $MarginContainer/VBoxContainer/MasterVolume/ValueLabel
@onready var music_slider = $MarginContainer/VBoxContainer/MusicVolume/HSlider
@onready var music_value_label = $MarginContainer/VBoxContainer/MusicVolume/ValueLabel
@onready var sfx_slider = $MarginContainer/VBoxContainer/SFXVolume/HSlider
@onready var sfx_value_label = $MarginContainer/VBoxContainer/SFXVolume/ValueLabel
@onready var back_btn = $MarginContainer/VBoxContainer/BackButton

# Audio bus indices
const MASTER_BUS = 0
const MUSIC_BUS = 1
const SFX_BUS = 2

func _ready():
	# Create audio buses if they don't exist
	_setup_audio_buses()
	
	# Load saved volumes or use defaults
	var master_volume = _load_volume("master_volume", 0.8)
	var music_volume = _load_volume("music_volume", 0.7)
	var sfx_volume = _load_volume("sfx_volume", 0.8)
	
	# Set slider values (0-100)
	master_slider.value = master_volume * 100
	music_slider.value = music_volume * 100
	sfx_slider.value = sfx_volume * 100
	
	# Apply volumes
	_apply_volume(MASTER_BUS, master_volume)
	_apply_volume(MUSIC_BUS, music_volume)
	_apply_volume(SFX_BUS, sfx_volume)
	
	# Update labels
	_update_label(master_value_label, master_volume)
	_update_label(music_value_label, music_volume)
	_update_label(sfx_value_label, sfx_volume)
	
	# Connect signals
	master_slider.value_changed.connect(_on_master_volume_changed)
	music_slider.value_changed.connect(_on_music_volume_changed)
	sfx_slider.value_changed.connect(_on_sfx_volume_changed)
	back_btn.pressed.connect(_on_back_pressed)

func _setup_audio_buses():
	# Ensure we have the required audio buses
	if AudioServer.bus_count < 3:
		# Add Music bus if it doesn't exist
		if AudioServer.get_bus_index("Music") == -1:
			AudioServer.add_bus(1)
			AudioServer.set_bus_name(1, "Music")
		
		# Add SFX bus if it doesn't exist
		if AudioServer.get_bus_index("SFX") == -1:
			AudioServer.add_bus(2)
			AudioServer.set_bus_name(2, "SFX")

func _on_master_volume_changed(value: float):
	var volume = value / 100.0
	_apply_volume(MASTER_BUS, volume)
	_update_label(master_value_label, volume)
	_save_volume("master_volume", volume)

func _on_music_volume_changed(value: float):
	var volume = value / 100.0
	_apply_volume(MUSIC_BUS, volume)
	_update_label(music_value_label, volume)
	_save_volume("music_volume", volume)

func _on_sfx_volume_changed(value: float):
	var volume = value / 100.0
	_apply_volume(SFX_BUS, volume)
	_update_label(sfx_value_label, volume)
	_save_volume("sfx_volume", volume)

func _apply_volume(bus_idx: int, volume: float):
	# Convert linear volume (0-1) to decibels
	if volume <= 0:
		AudioServer.set_bus_mute(bus_idx, true)
	else:
		AudioServer.set_bus_mute(bus_idx, false)
		var db = linear_to_db(volume)
		AudioServer.set_bus_volume_db(bus_idx, db)

func _update_label(label: Label, volume: float):
	label.text = "%d%%" % int(volume * 100)

func _save_volume(key: String, volume: float):
	var config = ConfigFile.new()
	var err = config.load("user://settings.cfg")
	if err != OK and err != ERR_FILE_NOT_FOUND:
		print("Error loading settings: ", err)
		return
	
	config.set_value("audio", key, volume)
	config.save("user://settings.cfg")

func _load_volume(key: String, default: float) -> float:
	var config = ConfigFile.new()
	var err = config.load("user://settings.cfg")
	if err != OK:
		return default
	
	return config.get_value("audio", key, default)

func _on_back_pressed():
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
