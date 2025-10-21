extends Node2D

const ENEMY_SCENE = preload("res://scenes/enemy.tscn")
const GEOMETRY_SELECTION_SCENE = preload("res://scenes/geometry_selection.tscn")

# These will be overridden by ConfigManager
var wave_enemy_count: int = 10
var base_spawn_interval: float = 2.0
var spawn_speedup_per_wave: float = 0.05
var min_spawn_interval: float = 0.5
var speed_increase_per_wave: float = 5.0

# Load from constants
var spawn_radius: float

var current_wave: int = 1
var enemies_spawned: int = 0
var enemies_alive: int = 0
var wave_active: bool = false
var game_over: bool = false

var geometry_selection_instance: Control = null

@onready var tower = $Tower
@onready var spawn_timer = $SpawnTimer
@onready var ui = $UI

func _ready():
	# Load constants
	spawn_radius = ConstantsManager.get_constant("level", "spawn_radius", 600.0)
	
	# Load configuration values from ConfigManager
	load_config_values()
	
	# Reset game state for new game
	GameManager.start_new_game()
	GeometryManager.reset_geometries()
	
	# IMPORTANT: Update tower with the new max health after persistent upgrades are applied
	tower.max_health = GameManager.tower_max_health
	tower.current_health = tower.max_health
	tower.health_changed.emit(tower.current_health, tower.max_health)
	
	spawn_timer.timeout.connect(_on_spawn_timer_timeout)
	
	tower.tower_destroyed.connect(_on_tower_destroyed)
	tower.health_changed.connect(_on_tower_health_changed)
	
	ui.start_wave_requested.connect(_on_start_wave)
	ui.upgrade_health_requested.connect(_on_upgrade_health)
	ui.upgrade_damage_requested.connect(_on_upgrade_damage)
	ui.upgrade_fire_rate_requested.connect(_on_upgrade_fire_rate)
	ui.upgrade_multi_shot_requested.connect(_on_upgrade_multi_shot)
	ui.geometry_continue_requested.connect(_on_geometry_continue)
	
	GameManager.souls_changed.connect(_on_souls_changed)
	
	update_ui()
	ui.update_wave(current_wave)
	
	# Auto-start wave 1 immediately
	ui.hide_upgrade_menu()
	_on_start_wave()

func load_config_values():
	var config = ConfigManager.current_config
	
	base_spawn_interval = config.base_spawn_interval
	spawn_speedup_per_wave = config.spawn_speedup_per_wave
	min_spawn_interval = config.min_spawn_interval
	wave_enemy_count = config.base_enemy_count
	speed_increase_per_wave = config.speed_increase_per_wave

func _on_start_wave():
	if wave_active or game_over:
		return
	
	wave_active = true
	enemies_spawned = 0
	enemies_alive = 0
	ui.hide_upgrade_menu()
	
	calculate_spawn_interval()
	spawn_timer.start()

func calculate_spawn_interval():
	var spawn_multiplier = 1.0 - (current_wave - 1) * spawn_speedup_per_wave
	spawn_multiplier = max(spawn_multiplier, min_spawn_interval / base_spawn_interval)
	spawn_timer.wait_time = base_spawn_interval * spawn_multiplier

func _on_spawn_timer_timeout():
	if enemies_spawned >= wave_enemy_count or game_over:
		spawn_timer.stop()
		return
	
	var burst_size = get_burst_size()
	
	for i in range(burst_size):
		if enemies_spawned >= wave_enemy_count:
			break
		spawn_enemy()
		enemies_spawned += 1
	
	if enemies_spawned >= wave_enemy_count:
		spawn_timer.stop()

func get_burst_size() -> int:
	var burst_chance_increase = (current_wave - 1) / 5
	var burst_chance = 0.2 + (burst_chance_increase * 0.1)
	
	if randf() < burst_chance and current_wave >= 3:
		if current_wave >= 10:
			return randi_range(2, 3)
		else:
			return 2
	else:
		return 1

func spawn_enemy():
	var enemy = ENEMY_SCENE.instantiate()
	
	var enemy_id = get_enemy_type_for_wave()
	var enemy_data = EnemyManager.get_enemy_data(enemy_id)
	
	if enemy_data == null:
		push_error("Failed to get enemy data for: " + enemy_id)
		enemy.queue_free()
		return
	
	# Apply wave scaling to speed
	var speed_multiplier = 1.0 + (current_wave - 1) * (speed_increase_per_wave / 100.0)
	speed_multiplier *= ConfigManager.current_config.global_speed_multiplier
	enemy_data.speed *= speed_multiplier
	
	# Apply geometry bonuses
	var bonuses = GeometryManager.get_geometry_bonuses(enemy_id)
	enemy_data.speed += bonuses.speed
	enemy_data.health += bonuses.health
	enemy_data.attack_damage += bonuses.damage
	
	# Initialize enemy with data
	enemy.initialize_with_data(enemy_data)
	
	# Random position around the map
	var angle = randf() * TAU
	var spawn_pos = Vector2(cos(angle), sin(angle)) * spawn_radius
	enemy.global_position = get_viewport_rect().size / 2 + spawn_pos
	
	enemy.set_tower_target(tower)
	enemy.enemy_died.connect(_on_enemy_died)
	
	add_child(enemy)
	enemies_alive += 1

func get_enemy_type_for_wave() -> String:
	return EnemyManager.get_random_enemy_for_wave(current_wave)

func _on_enemy_died():
	enemies_alive -= 1
	check_wave_completion.call_deferred()

func check_wave_completion():
	if not wave_active or game_over:
		return
	
	# FIX: Count actual enemies in scene tree instead of trusting counter
	# This ensures all enemy nodes are actually freed before completing wave
	var actual_enemies_alive = get_tree().get_nodes_in_group("enemies").size()
	
	# Wave is complete only if:
	# 1. All enemies have been spawned
	# 2. No enemies exist in the scene tree
	if enemies_spawned >= wave_enemy_count and actual_enemies_alive == 0:
		wave_completed()

func wave_completed():
	if game_over:
		return
	
	wave_active = false
	
	# Double-check: Freeze any remaining enemies (safety measure)
	freeze_all_enemies()
	
	current_wave += 1
	wave_enemy_count += ConfigManager.current_config.enemy_count_increase_per_wave
	
	var souls_earned = GameManager.souls_this_run
	GameManager.complete_wave()
	
	var will_show_geometry = GeometryManager.should_show_geometry_selection(current_wave)
	
	ui.show_wave_complete(souls_earned, will_show_geometry)
	ui.update_wave(current_wave)
	update_ui()

func _on_geometry_continue():
	if game_over:
		return
	
	show_geometry_selection()

func show_geometry_selection():
	geometry_selection_instance = GEOMETRY_SELECTION_SCENE.instantiate()
	ui.add_child(geometry_selection_instance)
	
	var choices = GeometryManager.generate_geometry_choices()
	geometry_selection_instance.setup_choices(choices)
	
	geometry_selection_instance.geometry_selected.connect(_on_geometry_selected)

func _on_geometry_selected(geometry: GeometryData):
	if game_over:
		if geometry_selection_instance:
			geometry_selection_instance.queue_free()
			geometry_selection_instance = null
		return
	
	GeometryManager.add_geometry(geometry)
	GeometryManager.print_active_geometries()
	
	if geometry_selection_instance:
		geometry_selection_instance.queue_free()
		geometry_selection_instance = null
	
	ui.show_upgrade_menu()

func _on_tower_destroyed():
	game_over = true
	wave_active = false
	spawn_timer.stop()
	
	freeze_all_enemies()
	
	var half_souls = GameManager.souls_this_run / 2
	GameManager.fail_wave()
	ui.show_game_over(half_souls)

func freeze_all_enemies():
	# Get all enemies and stop their processing
	var enemies = get_tree().get_nodes_in_group("enemies")
	for enemy in enemies:
		if is_instance_valid(enemy):
			enemy.set_physics_process(false)
			enemy.set_process(false)

func _on_tower_health_changed(current: int, maximum: int):
	ui.update_health(current, maximum)

func _on_souls_changed(new_souls: int):
	ui.update_souls(new_souls)
	update_upgrade_buttons()

func update_ui():
	ui.update_souls(GameManager.total_souls)
	ui.update_health(tower.current_health, tower.max_health)
	update_upgrade_buttons()

func update_upgrade_buttons():
	ui.update_upgrade_costs(
		GameManager.HEALTH_UPGRADE_COST,
		GameManager.DAMAGE_UPGRADE_COST,
		GameManager.FIRE_RATE_UPGRADE_COST,
		GameManager.MULTI_SHOT_UPGRADE_COST
	)

func _on_upgrade_health():
	if GameManager.upgrade_health():
		tower.reset_tower()
		update_ui()

func _on_upgrade_damage():
	if GameManager.upgrade_damage():
		update_ui()

func _on_upgrade_fire_rate():
	if GameManager.upgrade_fire_rate():
		tower.update_fire_rate()
		update_ui()

func _on_upgrade_multi_shot():
	if GameManager.upgrade_multi_shot():
		update_ui()
