extends Node
class_name EnemyData

# Enemy properties
var enemy_name: String = "Unknown"
var health: int = 1
var speed: float = 50.0
var attack_damage: int = 1
var attack_cooldown: float = 1.0
var souls_worth: int = 1
var shape: String = "circle"
var size: float = 15.0
var color: Color = Color.RED
var death_sound: String = ""
var description: String = ""
var min_wave: int = 1  # Minimum wave where this enemy can spawn

# Load enemy data from JSON file
static func load_from_file(file_path: String) -> EnemyData:
	var enemy_data = EnemyData.new()
	
	if not FileAccess.file_exists(file_path):
		push_error("Enemy data file not found: " + file_path)
		return enemy_data
	
	var file = FileAccess.open(file_path, FileAccess.READ)
	var json_string = file.get_as_text()
	file.close()
	
	var json = JSON.new()
	var error = json.parse(json_string)
	
	if error != OK:
		push_error("Error parsing enemy JSON: " + file_path)
		return enemy_data
	
	var data = json.data
	
	if typeof(data) != TYPE_DICTIONARY:
		push_error("Invalid enemy data format")
		return enemy_data
	
	# Load all properties
	enemy_data.enemy_name = data.get("name", "Unknown")
	enemy_data.health = data.get("health", 1)
	enemy_data.speed = data.get("speed", 50.0)
	enemy_data.attack_damage = data.get("attack_damage", 1)
	enemy_data.attack_cooldown = data.get("attack_cooldown", 1.0)
	enemy_data.souls_worth = data.get("souls_worth", 1)
	enemy_data.shape = data.get("shape", "circle")
	enemy_data.size = data.get("size", 15.0)
	enemy_data.death_sound = data.get("death_sound", "")
	enemy_data.description = data.get("description", "")
	enemy_data.min_wave = data.get("min_wave", 1)
	
	# Load color
	if data.has("color"):
		var col = data["color"]
		enemy_data.color = Color(
			col.get("r", 1.0),
			col.get("g", 0.0),
			col.get("b", 0.0),
			col.get("a", 1.0)
		)
	
	return enemy_data

# Create a copy of this enemy data
func duplicate_data() -> EnemyData:
	var copy = EnemyData.new()
	copy.enemy_name = enemy_name
	copy.health = health
	copy.speed = speed
	copy.attack_damage = attack_damage
	copy.attack_cooldown = attack_cooldown
	copy.souls_worth = souls_worth
	copy.shape = shape
	copy.size = size
	copy.color = color
	copy.death_sound = death_sound
	copy.description = description
	copy.min_wave = min_wave
	return copy
