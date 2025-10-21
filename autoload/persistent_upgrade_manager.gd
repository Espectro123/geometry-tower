extends Node

# Persistent upgrade system - upgrades that persist between runs

signal persistent_souls_changed(new_souls)
signal upgrade_purchased(upgrade_id, new_level)

# Persistent souls (separate from run souls)
var persistent_souls: int = 0

# Upgrade levels (persisted)
var upgrade_levels: Dictionary = {}

# Upgrade configuration (loaded from JSON)
var upgrade_config: Dictionary = {}

# Save file path
var save_file_path: String = "user://persistent_upgrades.save"

func _ready():
	load_upgrade_config()
	load_persistent_data()

func load_upgrade_config():
	var file_path = "res://data/persistent_upgrades.json"
	
	if not FileAccess.file_exists(file_path):
		push_error("Persistent upgrades config not found: " + file_path)
		return
	
	var file = FileAccess.open(file_path, FileAccess.READ)
	var json_string = file.get_as_text()
	file.close()
	
	var json = JSON.new()
	var error = json.parse(json_string)
	
	if error != OK:
		push_error("Error parsing persistent upgrades JSON")
		return
	
	upgrade_config = json.data
	
	# Load save file path from config
	if upgrade_config.has("settings") and upgrade_config["settings"].has("save_file_path"):
		save_file_path = upgrade_config["settings"]["save_file_path"]
	
	# Initialize upgrade levels to 0
	if upgrade_config.has("upgrades"):
		for upgrade_id in upgrade_config["upgrades"].keys():
			if not upgrade_levels.has(upgrade_id):
				upgrade_levels[upgrade_id] = 0

func get_upgrade_info(upgrade_id: String) -> Dictionary:
	if upgrade_config.has("upgrades") and upgrade_config["upgrades"].has(upgrade_id):
		return upgrade_config["upgrades"][upgrade_id]
	return {}

func get_upgrade_level(upgrade_id: String) -> int:
	return upgrade_levels.get(upgrade_id, 0)

func get_upgrade_cost(upgrade_id: String) -> int:
	var info = get_upgrade_info(upgrade_id)
	if info.is_empty():
		return 0
	
	var current_level = get_upgrade_level(upgrade_id)
	var base_cost = info.get("base_cost", 10)
	var cost_increase = info.get("cost_increase_per_level", 5)
	
	# Cost = base_cost + (current_level * cost_increase)
	return base_cost + (current_level * cost_increase)

func can_afford_upgrade(upgrade_id: String) -> bool:
	var cost = get_upgrade_cost(upgrade_id)
	return persistent_souls >= cost

func is_upgrade_maxed(upgrade_id: String) -> bool:
	var info = get_upgrade_info(upgrade_id)
	if info.is_empty():
		return true
	
	var current_level = get_upgrade_level(upgrade_id)
	var max_level = info.get("max_level", 10)
	return current_level >= max_level

func purchase_upgrade(upgrade_id: String) -> bool:
	# Check if upgrade exists
	var info = get_upgrade_info(upgrade_id)
	if info.is_empty():
		return false
	
	# Check if already maxed
	if is_upgrade_maxed(upgrade_id):
		return false
	
	# Check if can afford
	var cost = get_upgrade_cost(upgrade_id)
	if persistent_souls < cost:
		return false
	
	# Purchase upgrade
	persistent_souls -= cost
	upgrade_levels[upgrade_id] += 1
	
	# Emit signals
	persistent_souls_changed.emit(persistent_souls)
	upgrade_purchased.emit(upgrade_id, upgrade_levels[upgrade_id])
	
	# Save data
	save_persistent_data()
	
	print("Purchased upgrade: ", upgrade_id, " to level ", upgrade_levels[upgrade_id])
	
	return true

func reset_all_upgrades():
	# Refund all spent souls
	var total_refund = calculate_total_spent_souls()
	persistent_souls += total_refund
	
	# Reset all levels to 0
	for upgrade_id in upgrade_levels.keys():
		upgrade_levels[upgrade_id] = 0
	
	# Save data
	save_persistent_data()
	persistent_souls_changed.emit(persistent_souls)

func calculate_total_spent_souls() -> int:
	var total = 0
	
	for upgrade_id in upgrade_levels.keys():
		var level = upgrade_levels[upgrade_id]
		if level > 0:
			var info = get_upgrade_info(upgrade_id)
			var base_cost = info.get("base_cost", 10)
			var cost_increase = info.get("cost_increase_per_level", 5)
			
			# Sum of arithmetic sequence: n/2 * (first_term + last_term)
			# First term = base_cost, Last term = base_cost + (level-1) * cost_increase
			for i in range(level):
				total += base_cost + (i * cost_increase)
	
	return total

func add_persistent_souls(amount: int):
	persistent_souls += amount
	persistent_souls_changed.emit(persistent_souls)
	save_persistent_data()

func add_souls_from_run(run_souls: int, victory: bool):
	var multiplier = 1.0
	
	if upgrade_config.has("settings"):
		if victory:
			multiplier = upgrade_config["settings"].get("souls_gain_on_victory_multiplier", 1.0)
		else:
			multiplier = upgrade_config["settings"].get("souls_gain_on_death_multiplier", 0.5)
	
	var souls_to_add = int(run_souls * multiplier)
	add_persistent_souls(souls_to_add)
	print("Added ", souls_to_add, " persistent souls. Total: ", persistent_souls)

# Get total bonus from an upgrade
func get_upgrade_bonus(upgrade_id: String) -> float:
	var level = get_upgrade_level(upgrade_id)
	if level == 0:
		return 0.0
	
	var info = get_upgrade_info(upgrade_id)
	if info.is_empty():
		return 0.0
	
	var value_per_level = info.get("value_per_level", 0.0)
	return level * value_per_level

# Check if an unlock is purchased
func is_unlocked(upgrade_id: String) -> bool:
	var info = get_upgrade_info(upgrade_id)
	if info.get("value_type", "") == "unlock":
		return get_upgrade_level(upgrade_id) >= 1
	return false

# Apply persistent upgrades to game
func apply_persistent_upgrades():
	print("=== APPLYING PERSISTENT UPGRADES ===")
	
	# Fire rate bonus
	var fire_rate_bonus = get_upgrade_bonus("fire_rate")
	if fire_rate_bonus > 0:
		print("Fire Rate Bonus: +", fire_rate_bonus, " (", (fire_rate_bonus * 100), "%)")
		GameManager.tower_fire_rate += fire_rate_bonus
	
	# Max health bonus
	var health_bonus = get_upgrade_bonus("max_health")
	if health_bonus > 0:
		print("Max Health Bonus: +", int(health_bonus), " HP")
		GameManager.tower_max_health += int(health_bonus)
	
	# Base damage bonus
	var damage_bonus = get_upgrade_bonus("base_damage")
	if damage_bonus > 0:
		print("Base Damage Bonus: +", int(damage_bonus))
		GameManager.projectile_damage += int(damage_bonus)
	
	# Starting multishot bonus
	var multishot_bonus = get_upgrade_bonus("starting_multishot")
	if multishot_bonus > 0:
		print("Starting Multishot Bonus: +", int(multishot_bonus), " projectiles")
		GameManager.projectiles_per_shot += int(multishot_bonus)
	
	# Log projectile upgrades (applied when creating projectiles)
	var size_bonus = get_upgrade_bonus("projectile_size")
	if size_bonus > 0:
		print("Projectile Size Bonus: +", (size_bonus * 100), "%")
	
	var speed_bonus = get_upgrade_bonus("projectile_speed")
	if speed_bonus > 0:
		print("Projectile Speed Bonus: +", (speed_bonus * 100), "%")
	
	print("Final GameManager.tower_max_health: ", GameManager.tower_max_health)
	print("=== UPGRADES APPLIED ===")

# Get all upgrade IDs
func get_all_upgrade_ids() -> Array:
	if upgrade_config.has("upgrades"):
		return upgrade_config["upgrades"].keys()
	return []

# Save persistent data
func save_persistent_data():
	var save_data = {
		"persistent_souls": persistent_souls,
		"upgrade_levels": upgrade_levels
	}
	
	var file = FileAccess.open(save_file_path, FileAccess.WRITE)
	if file == null:
		push_error("Failed to open save file for writing")
		return
	
	file.store_string(JSON.stringify(save_data))
	file.close()

# Load persistent data
func load_persistent_data():
	if not FileAccess.file_exists(save_file_path):
		# No save file, start fresh
		persistent_souls = 0
		return
	
	var file = FileAccess.open(save_file_path, FileAccess.READ)
	if file == null:
		push_error("Failed to open save file for reading")
		return
	
	var json_string = file.get_as_text()
	file.close()
	
	var json = JSON.new()
	var error = json.parse(json_string)
	
	if error != OK:
		push_error("Failed to parse save file")
		return
	
	var save_data = json.data
	
	if save_data is Dictionary:
		persistent_souls = save_data.get("persistent_souls", 0)
		
		var loaded_levels = save_data.get("upgrade_levels", {})
		if loaded_levels is Dictionary:
			upgrade_levels = loaded_levels
	
	print("Loaded persistent upgrades. Souls: ", persistent_souls)
	print("Upgrade levels: ", upgrade_levels)
	
	persistent_souls_changed.emit(persistent_souls)
