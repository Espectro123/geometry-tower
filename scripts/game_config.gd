extends Node
class_name GameConfig

# Configuration data
var config_name: String = "Normal"
var description: String = ""

# Spawn settings
var base_spawn_interval: float = 2.0
var spawn_speedup_per_wave: float = 0.05
var min_spawn_interval: float = 0.5
var base_enemy_count: int = 10
var enemy_count_increase_per_wave: int = 5

# Enemy settings
var global_speed_multiplier: float = 1.0
var speed_increase_per_wave: float = 5.0

# Upgrade costs
var health_upgrade_cost: int = 5
var damage_upgrade_cost: int = 5
var fire_rate_upgrade_cost: int = 7
var multi_shot_upgrade_cost: int = 10

# Tower settings
var starting_health: int = 10

# Reward settings
var soul_multiplier: float = 1.0

# Geometry settings
var geometries_enabled: bool = true
var geometry_frequency: int = 3
var geometry_multiplier: float = 1.0

# Load configuration from JSON file
static func load_from_file(file_path: String) -> GameConfig:
	var config = GameConfig.new()
	
	if not FileAccess.file_exists(file_path):
		push_error("Config file not found: " + file_path)
		return config
	
	var file = FileAccess.open(file_path, FileAccess.READ)
	var json_string = file.get_as_text()
	file.close()
	
	var json = JSON.new()
	var error = json.parse(json_string)
	
	if error != OK:
		push_error("Error parsing config JSON: " + file_path)
		return config
	
	var data = json.data
	
	if typeof(data) != TYPE_DICTIONARY:
		push_error("Invalid config data format")
		return config
	
	# Load basic info
	config.config_name = data.get("config_name", "Unknown")
	config.description = data.get("description", "")
	
	# Load spawn settings
	if data.has("spawn_settings"):
		var spawn = data["spawn_settings"]
		config.base_spawn_interval = spawn.get("base_spawn_interval", 2.0)
		config.spawn_speedup_per_wave = spawn.get("spawn_speedup_per_wave", 0.05)
		config.min_spawn_interval = spawn.get("min_spawn_interval", 0.5)
		config.base_enemy_count = spawn.get("base_enemy_count", 10)
		config.enemy_count_increase_per_wave = spawn.get("enemy_count_increase_per_wave", 5)
	
	# Load enemy settings
	if data.has("enemy_settings"):
		var enemy = data["enemy_settings"]
		config.global_speed_multiplier = enemy.get("global_speed_multiplier", 1.0)
		config.speed_increase_per_wave = enemy.get("speed_increase_per_wave", 5.0)
	
	# Load upgrade costs
	if data.has("upgrade_costs"):
		var costs = data["upgrade_costs"]
		config.health_upgrade_cost = costs.get("health_upgrade_cost", 5)
		config.damage_upgrade_cost = costs.get("damage_upgrade_cost", 5)
		config.fire_rate_upgrade_cost = costs.get("fire_rate_upgrade_cost", 7)
		config.multi_shot_upgrade_cost = costs.get("multi_shot_upgrade_cost", 10)
	
	# Load tower settings
	if data.has("tower_settings"):
		var tower = data["tower_settings"]
		config.starting_health = tower.get("starting_health", 10)
	
	# Load reward settings
	if data.has("reward_settings"):
		var rewards = data["reward_settings"]
		config.soul_multiplier = rewards.get("soul_multiplier", 1.0)
	
	# Load geometry settings
	if data.has("geometry_settings"):
		var geometry = data["geometry_settings"]
		config.geometries_enabled = geometry.get("geometries_enabled", true)
		config.geometry_frequency = geometry.get("geometry_frequency", 3)
		config.geometry_multiplier = geometry.get("geometry_multiplier", 1.0)
	
	return config

# Print configuration summary
func print_summary():
	print("=== Game Configuration: %s ===" % config_name)
	print("Description: %s" % description)
	print("Spawn Interval: %.2f -> %.2f (speedup: %.2f per wave)" % [base_spawn_interval, min_spawn_interval, spawn_speedup_per_wave])
	print("Enemy Count: %d + %d per wave" % [base_enemy_count, enemy_count_increase_per_wave])
	print("Enemy Speed: %.1fx global, +%.1f%% per wave" % [global_speed_multiplier, speed_increase_per_wave])
	print("Upgrade Costs: H=%d D=%d F=%d M=%d" % [health_upgrade_cost, damage_upgrade_cost, fire_rate_upgrade_cost, multi_shot_upgrade_cost])
	print("Tower Starting Health: %d" % starting_health)
	print("Soul Multiplier: %.1fx" % soul_multiplier)
	print("Geometries: %s (Every %d waves, %.1fx multiplier)" % ["Enabled" if geometries_enabled else "Disabled", geometry_frequency, geometry_multiplier])
	print("=====================================")
