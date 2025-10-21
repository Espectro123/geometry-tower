extends Node

# ISSUE #9 FIX: Centralized constants manager
# Loads all game constants from JSON file
# Usage: ConstantsManager.get_constant("tower", "base_shoot_cooldown")

var constants: Dictionary = {}

func _ready():
	load_constants()
	print("ConstantsManager initialized with %d categories" % constants.size())

func load_constants():
	var file_path = "res://data/game_constants.json"
	
	if not FileAccess.file_exists(file_path):
		push_error("Constants file not found: " + file_path)
		return
	
	var file = FileAccess.open(file_path, FileAccess.READ)
	var json_string = file.get_as_text()
	file.close()
	
	var json = JSON.new()
	var error = json.parse(json_string)
	
	if error != OK:
		push_error("Error parsing constants JSON: " + json.get_error_message())
		return
	
	constants = json.data
	
	# Remove metadata
	if constants.has("game_constants"):
		constants.erase("game_constants")

# Get a constant value
func get_constant(category: String, key: String, default_value = null):
	if not constants.has(category):
		push_warning("Constant category not found: " + category)
		return default_value
	
	if not constants[category].has(key):
		push_warning("Constant key not found: %s.%s" % [category, key])
		return default_value
	
	var constant_data = constants[category][key]
	
	# Return the value from the constant data
	if constant_data is Dictionary and constant_data.has("value"):
		return constant_data["value"]
	
	return default_value

# Get constant description (useful for tooltips/documentation)
func get_constant_description(category: String, key: String) -> String:
	if not constants.has(category) or not constants[category].has(key):
		return ""
	
	var constant_data = constants[category][key]
	if constant_data is Dictionary and constant_data.has("description"):
		return constant_data["description"]
	
	return ""

# Get all constants in a category
func get_category(category: String) -> Dictionary:
	if not constants.has(category):
		return {}
	return constants[category]

# Print all constants (for debugging)
func print_all_constants():
	print("\n=== GAME CONSTANTS ===")
	for category in constants.keys():
		print("\n[%s]" % category.to_upper())
		for key in constants[category].keys():
			var data = constants[category][key]
			if data is Dictionary:
				print("  %s = %s (%s)" % [key, data.get("value", "N/A"), data.get("unit", "")])
				print("    -> %s" % data.get("description", "No description"))
	print("\n===================\n")
