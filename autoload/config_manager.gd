extends Node

# Current active configuration
var current_config: GameConfig = null

# Which config file to load (change this to switch difficulty)
const CONFIG_FILE: String = "res://data/config/game_config.json"

func _ready():
	load_configuration()

func load_configuration(config_path: String = CONFIG_FILE):
	current_config = GameConfig.load_from_file(config_path)
	current_config.print_summary()
	
	# Apply configuration to GameManager
	apply_to_game_manager()

func apply_to_game_manager():
	# Update upgrade costs in GameManager
	GameManager.HEALTH_UPGRADE_COST = current_config.health_upgrade_cost
	GameManager.DAMAGE_UPGRADE_COST = current_config.damage_upgrade_cost
	GameManager.FIRE_RATE_UPGRADE_COST = current_config.fire_rate_upgrade_cost
	GameManager.MULTI_SHOT_UPGRADE_COST = current_config.multi_shot_upgrade_cost
	
	# Update tower starting health
	GameManager.tower_max_health = current_config.starting_health
	
	print("Configuration applied to GameManager")

# Convenience functions to switch difficulty
func load_easy_mode():
	load_configuration("res://data/config/easy_mode.json")

func load_normal_mode():
	load_configuration("res://data/config/game_config.json")

func load_hard_mode():
	load_configuration("res://data/config/hard_mode.json")

func load_insane_mode():
	load_configuration("res://data/config/insane_mode.json")

# Get current difficulty name for display
func get_difficulty_name() -> String:
	if current_config:
		return current_config.config_name
	return "Unknown"
