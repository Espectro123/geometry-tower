extends Node

# Dictionary to store all loaded enemy types
var enemy_types: Dictionary = {}

func _ready():
	load_all_enemies()

func load_all_enemies():
	var enemy_dir = "res://data/enemies/"
	var dir = DirAccess.open(enemy_dir)
	
	if dir == null:
		push_error("Failed to open enemy data directory")
		return
	
	dir.list_dir_begin()
	var file_name = dir.get_next()
	
	while file_name != "":
		if not dir.current_is_dir() and file_name.ends_with(".json"):
			var full_path = enemy_dir + file_name
			var enemy_id = file_name.get_basename()
			var enemy_data = EnemyData.load_from_file(full_path)
			enemy_types[enemy_id] = enemy_data
			print("Loaded enemy type: ", enemy_id, " - ", enemy_data.enemy_name)
		
		file_name = dir.get_next()
	
	dir.list_dir_end()
	print("Total enemy types loaded: ", enemy_types.size())

func get_enemy_data(enemy_id: String) -> EnemyData:
	if enemy_types.has(enemy_id):
		return enemy_types[enemy_id].duplicate_data()
	else:
		push_error("Enemy type not found: " + enemy_id)
		return null

func get_all_enemy_ids() -> Array:
	return enemy_types.keys()

func get_random_enemy_id() -> String:
	var ids = get_all_enemy_ids()
	if ids.size() > 0:
		return ids[randi() % ids.size()]
	return ""

func get_enemies_for_wave(wave: int) -> Array:
	var available = []
	for enemy_id in enemy_types.keys():
		var enemy = enemy_types[enemy_id]
		if enemy.min_wave <= wave:
			available.append(enemy_id)
	return available

func get_random_enemy_for_wave(wave: int) -> String:
	var available = get_enemies_for_wave(wave)
	if available.size() > 0:
		return available[randi() % available.size()]
	return "grunt"  # Fallback
