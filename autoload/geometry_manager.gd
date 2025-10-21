extends Node

# Active geometries for current run
var active_geometries: Array[GeometryData] = []

func _ready():
	print("GeometryManager initialized")

# Reset geometries for new game
func reset_geometries():
	active_geometries.clear()
	print("Geometries reset")

# Add a selected geometry
func add_geometry(geometry: GeometryData):
	active_geometries.append(geometry)
	print("Geometry added: %s" % geometry.display_name)

# Generate 3 random geometry choices
func generate_geometry_choices() -> Array[GeometryData]:
	var choices: Array[GeometryData] = []
	var available_geometries = get_all_possible_geometries()
	
	# Shuffle and pick 3 unique geometries
	available_geometries.shuffle()
	
	for i in range(min(3, available_geometries.size())):
		var geometry = available_geometries[i]
		# Apply difficulty multiplier
		var multiplied = geometry.with_multiplier(ConfigManager.current_config.geometry_multiplier)
		choices.append(multiplied)
	
	return choices

# Get all possible geometries (base templates)
func get_all_possible_geometries() -> Array[GeometryData]:
	var geometries: Array[GeometryData] = []
	
	# Get all enemy types
	var enemy_types = EnemyManager.get_all_enemy_ids()
	
	# Create geometries for each enemy type
	for enemy_id in enemy_types:
		# Speed increase
		geometries.append(GeometryData.new(GeometryData.GeometryType.SPEED, enemy_id, 1))
		# Health increase
		geometries.append(GeometryData.new(GeometryData.GeometryType.HEALTH, enemy_id, 1))
		# Damage increase
		geometries.append(GeometryData.new(GeometryData.GeometryType.DAMAGE, enemy_id, 1))
	
	# Add "all enemies" geometries
	geometries.append(GeometryData.new(GeometryData.GeometryType.SPEED, "all", 1))
	geometries.append(GeometryData.new(GeometryData.GeometryType.HEALTH, "all", 1))
	geometries.append(GeometryData.new(GeometryData.GeometryType.DAMAGE, "all", 1))
	
	return geometries

# Calculate total geometry bonuses for a specific enemy
func get_geometry_bonuses(enemy_id: String) -> Dictionary:
	var bonuses = {
		"speed": 0,
		"health": 0,
		"damage": 0
	}
	
	for geometry in active_geometries:
		if geometry.affects_enemy(enemy_id):
			match geometry.type:
				GeometryData.GeometryType.SPEED:
					bonuses.speed += geometry.value_increase
				GeometryData.GeometryType.HEALTH:
					bonuses.health += geometry.value_increase
				GeometryData.GeometryType.DAMAGE:
					bonuses.damage += geometry.value_increase
	
	return bonuses

# Check if we should show geometry selection this wave
func should_show_geometry_selection(wave_number: int) -> bool:
	var config = ConfigManager.current_config
	
	if not config.geometries_enabled:
		return false
	
	if config.geometry_frequency <= 0:
		return false
	
	return wave_number % config.geometry_frequency == 0

# Get summary of active geometries
func get_active_geometries_summary() -> String:
	if active_geometries.is_empty():
		return "No active geometries"
	
	var summary = "Active Geometries:\n"
	for geometry in active_geometries:
		summary += "- %s\n" % geometry.display_name
	
	return summary

# Debug: Print all active geometries
func print_active_geometries():
	print("=== Active Geometries ===")
	if active_geometries.is_empty():
		print("None")
	else:
		for geometry in active_geometries:
			print("- %s: %s" % [geometry.display_name, geometry.description])
	print("========================")
