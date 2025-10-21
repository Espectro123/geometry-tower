extends Node

# Game state signals
signal souls_changed(new_souls)
signal wave_completed(souls_earned)
signal game_over()

# Player stats
var total_souls: int = 0
var souls_this_run: int = 0

# Tower upgrades (temporary, reset each run)
var tower_max_health: int = 10
var projectile_damage: int = 1
var projectiles_per_shot: int = 1
var tower_fire_rate: float = 1.0

# Load upgrade constants
var HEALTH_UPGRADE_COST: int
var DAMAGE_UPGRADE_COST: int
var MULTI_SHOT_UPGRADE_COST: int
var FIRE_RATE_UPGRADE_COST: int

var HEALTH_UPGRADE_AMOUNT: int
var DAMAGE_UPGRADE_AMOUNT: int
var FIRE_RATE_UPGRADE_AMOUNT: float
var MULTI_SHOT_UPGRADE_AMOUNT: int

var MAX_FIRE_RATE: float
var MAX_MULTI_SHOT: int
var MAX_HEALTH: int
var MAX_DAMAGE: int

func _ready():
	# Load all constants
	HEALTH_UPGRADE_COST = ConstantsManager.get_constant("upgrades", "health_upgrade_cost", 5)
	DAMAGE_UPGRADE_COST = ConstantsManager.get_constant("upgrades", "damage_upgrade_cost", 5)
	MULTI_SHOT_UPGRADE_COST = ConstantsManager.get_constant("upgrades", "multi_shot_upgrade_cost", 10)
	FIRE_RATE_UPGRADE_COST = ConstantsManager.get_constant("upgrades", "fire_rate_upgrade_cost", 7)
	
	HEALTH_UPGRADE_AMOUNT = ConstantsManager.get_constant("upgrades", "health_upgrade_amount", 5)
	DAMAGE_UPGRADE_AMOUNT = ConstantsManager.get_constant("upgrades", "damage_upgrade_amount", 1)
	FIRE_RATE_UPGRADE_AMOUNT = ConstantsManager.get_constant("upgrades", "fire_rate_upgrade_amount", 0.25)
	MULTI_SHOT_UPGRADE_AMOUNT = ConstantsManager.get_constant("upgrades", "multi_shot_upgrade_amount", 1)
	
	MAX_FIRE_RATE = ConstantsManager.get_constant("upgrades", "max_fire_rate", 4.0)
	MAX_MULTI_SHOT = ConstantsManager.get_constant("upgrades", "max_multi_shot", 10)
	MAX_HEALTH = ConstantsManager.get_constant("upgrades", "max_health", 200)
	MAX_DAMAGE = ConstantsManager.get_constant("upgrades", "max_damage", 50)

func add_soul():
	# Apply soul multiplier from config
	var soul_value = int(ConfigManager.current_config.soul_multiplier)
	souls_this_run += soul_value
	var combined_souls = total_souls + souls_this_run
	souls_changed.emit(combined_souls)

func complete_wave():
	total_souls += souls_this_run
	souls_changed.emit(total_souls)
	wave_completed.emit(souls_this_run)
	
	# Transfer run souls to persistent souls (full amount on victory)
	PersistentUpgradeManager.add_souls_from_run(souls_this_run, true)
	
	souls_this_run = 0

func fail_wave():
	var half_souls = ceili(souls_this_run / 2.0)
	total_souls += half_souls
	souls_changed.emit(total_souls)
	
	# Transfer run souls to persistent souls (half amount on death)
	PersistentUpgradeManager.add_souls_from_run(souls_this_run, false)
	
	souls_this_run = 0

func upgrade_health() -> bool:
	if tower_max_health >= MAX_HEALTH:
		return false
	
	if total_souls >= HEALTH_UPGRADE_COST:
		total_souls -= HEALTH_UPGRADE_COST
		tower_max_health += HEALTH_UPGRADE_AMOUNT
		tower_max_health = min(tower_max_health, MAX_HEALTH)
		souls_changed.emit(total_souls)
		return true
	return false

func upgrade_damage() -> bool:
	if projectile_damage >= MAX_DAMAGE:
		return false
	
	if total_souls >= DAMAGE_UPGRADE_COST:
		total_souls -= DAMAGE_UPGRADE_COST
		projectile_damage += DAMAGE_UPGRADE_AMOUNT
		projectile_damage = min(projectile_damage, MAX_DAMAGE)
		souls_changed.emit(total_souls)
		return true
	return false

func upgrade_multi_shot() -> bool:
	if projectiles_per_shot >= MAX_MULTI_SHOT:
		return false
	
	if total_souls >= MULTI_SHOT_UPGRADE_COST:
		total_souls -= MULTI_SHOT_UPGRADE_COST
		projectiles_per_shot += MULTI_SHOT_UPGRADE_AMOUNT
		projectiles_per_shot = min(projectiles_per_shot, MAX_MULTI_SHOT)
		souls_changed.emit(total_souls)
		return true
	return false

func upgrade_fire_rate() -> bool:
	if tower_fire_rate >= MAX_FIRE_RATE:
		return false
	
	if total_souls >= FIRE_RATE_UPGRADE_COST:
		total_souls -= FIRE_RATE_UPGRADE_COST
		tower_fire_rate += FIRE_RATE_UPGRADE_AMOUNT
		tower_fire_rate = min(tower_fire_rate, MAX_FIRE_RATE)
		souls_changed.emit(total_souls)
		return true
	return false

func start_new_game():
	# Reset run souls to 0
	souls_this_run = 0
	total_souls = 0  # No souls during run
	
	# Reset tower stats to base + persistent bonuses
	tower_max_health = ConfigManager.current_config.starting_health
	projectile_damage = 1
	projectiles_per_shot = 1
	tower_fire_rate = 1.0
	
	# Apply persistent upgrades
	PersistentUpgradeManager.apply_persistent_upgrades()

func reset_all():
	total_souls = 0
	souls_this_run = 0
	tower_max_health = 10
	projectile_damage = 1
	projectiles_per_shot = 1
	tower_fire_rate = 1.0

# Helper functions to check if at maximum
func is_health_maxed() -> bool:
	return tower_max_health >= MAX_HEALTH

func is_damage_maxed() -> bool:
	return projectile_damage >= MAX_DAMAGE

func is_multi_shot_maxed() -> bool:
	return projectiles_per_shot >= MAX_MULTI_SHOT

func is_fire_rate_maxed() -> bool:
	return tower_fire_rate >= MAX_FIRE_RATE
