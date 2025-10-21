extends Resource
class_name GeometryData

# Geometry types
enum GeometryType {
	SPEED,
	HEALTH,
	DAMAGE,
	DEATH_EFFECT  # For future implementation
}

# Properties
var type: GeometryType
var target_enemy_id: String  # Enemy ID or "all" for all enemies
var value_increase: int
var display_name: String
var description: String

func _init(p_type: GeometryType = GeometryType.SPEED, p_target: String = "all", p_value: int = 1):
	type = p_type
	target_enemy_id = p_target
	value_increase = p_value
	generate_display_info()

func generate_display_info():
	# Generate human-readable name and description
	var enemy_name = get_enemy_display_name()
	var effect_text = get_effect_text()
	
	display_name = "%s: %s" % [enemy_name, effect_text]
	description = "Increases %s for %s by %d" % [get_stat_name(), enemy_name, value_increase]

func get_enemy_display_name() -> String:
	if target_enemy_id == "all":
		return "All Enemies"
	else:
		# Get proper enemy name from EnemyManager
		var enemy_data = EnemyManager.get_enemy_data(target_enemy_id)
		if enemy_data:
			return enemy_data.enemy_name
		return target_enemy_id.capitalize()

func get_effect_text() -> String:
	match type:
		GeometryType.SPEED:
			return "+%d Speed" % value_increase
		GeometryType.HEALTH:
			return "+%d Health" % value_increase
		GeometryType.DAMAGE:
			return "+%d Damage" % value_increase
		GeometryType.DEATH_EFFECT:
			return "Death Effect"
		_:
			return "Unknown"

func get_stat_name() -> String:
	match type:
		GeometryType.SPEED:
			return "Speed"
		GeometryType.HEALTH:
			return "Health"
		GeometryType.DAMAGE:
			return "Damage"
		GeometryType.DEATH_EFFECT:
			return "Death Effect"
		_:
			return "Unknown"

func affects_enemy(enemy_id: String) -> bool:
	return target_enemy_id == "all" or target_enemy_id == enemy_id

# Create a copy with multiplied value
func with_multiplier(multiplier: float) -> GeometryData:
	var new_geometry = GeometryData.new(type, target_enemy_id, int(value_increase * multiplier))
	return new_geometry
