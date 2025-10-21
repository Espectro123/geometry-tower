extends StaticBody2D

signal health_changed(current_health, max_health)
signal tower_destroyed()

const PROJECTILE_SCENE = preload("res://scenes/projectile.tscn")

var current_health: int
var max_health: int
var can_shoot: bool = true

# Load from constants
var base_shoot_cooldown: float
var multi_shot_angle_degrees: float

# Current projectile type
var current_projectile_data: ProjectileData = null

@onready var shoot_timer = $ShootTimer
@onready var sprite = $Sprite2D

func _ready():
	# Load constants
	base_shoot_cooldown = ConstantsManager.get_constant("tower", "base_shoot_cooldown", 0.5)
	multi_shot_angle_degrees = ConstantsManager.get_constant("tower", "multi_shot_angle_step_degrees", 15.0)
	
	# Add tower to group so enemies can detect it
	add_to_group("tower")
	
	max_health = GameManager.tower_max_health
	current_health = max_health
	health_changed.emit(current_health, max_health)
	
	# Set default projectile type (or homing if unlocked)
	if PersistentUpgradeManager.is_unlocked("unlock_homing"):
		set_projectile_type_homing()
	else:
		set_projectile_type_linear()
	
	update_fire_rate()
	shoot_timer.timeout.connect(_on_shoot_timer_timeout)

func _process(delta):
	# Rotate tower to face mouse
	var mouse_pos = get_global_mouse_position()
	look_at(mouse_pos)

func _input(event):
	# Shoot on mouse click or screen touch
	if event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT and can_shoot:
			shoot()
	elif event is InputEventScreenTouch:
		if event.pressed and can_shoot:
			shoot()
	
	# TESTING: Quick keys to change projectile types (only if homing unlocked)
	if event is InputEventKey and event.pressed and PersistentUpgradeManager.is_unlocked("unlock_homing"):
		match event.keycode:
			KEY_1:
				set_projectile_type_linear()
				print("Projectile: LINEAR")
			KEY_2:
				set_projectile_type_sine_wave()
				print("Projectile: SINE WAVE")
			KEY_3:
				set_projectile_type_homing()
				print("Projectile: HOMING")
			KEY_4:
				set_projectile_type_spiral()
				print("Projectile: SPIRAL")
			KEY_5:
				set_projectile_type_zigzag()
				print("Projectile: ZIGZAG")
			KEY_6:
				set_projectile_type_accelerating()
				print("Projectile: ACCELERATING")

func shoot():
	can_shoot = false
	update_fire_rate()
	shoot_timer.start()
	
	var num_projectiles = GameManager.projectiles_per_shot
	var angle_step = deg_to_rad(multi_shot_angle_degrees)
	var start_angle = -(num_projectiles - 1) * angle_step / 2.0
	
	for i in range(num_projectiles):
		var projectile = PROJECTILE_SCENE.instantiate()
		var angle_offset = start_angle + i * angle_step
		
		projectile.global_position = global_position
		projectile.rotation = rotation + angle_offset
		
		# Apply projectile data
		if current_projectile_data:
			var proj_data = current_projectile_data.duplicate_data()
			proj_data.damage = GameManager.projectile_damage
			
			# Apply persistent upgrade bonuses
			apply_persistent_projectile_bonuses(proj_data)
			
			projectile.initialize_with_data(proj_data)
		else:
			projectile.damage = GameManager.projectile_damage
		
		get_parent().add_child(projectile)

func apply_persistent_projectile_bonuses(proj_data: ProjectileData):
	# Apply projectile size bonus
	var size_bonus = PersistentUpgradeManager.get_upgrade_bonus("projectile_size")
	if size_bonus > 0:
		proj_data.size *= (1.0 + size_bonus)
	
	# Apply projectile speed bonus
	var speed_bonus = PersistentUpgradeManager.get_upgrade_bonus("projectile_speed")
	if speed_bonus > 0:
		proj_data.base_speed *= (1.0 + speed_bonus)

func update_fire_rate():
	# Calculate actual cooldown based on fire rate multiplier
	shoot_timer.wait_time = base_shoot_cooldown / GameManager.tower_fire_rate

func _on_shoot_timer_timeout():
	can_shoot = true

func take_damage(amount: int):
	current_health -= amount
	current_health = max(0, current_health)
	health_changed.emit(current_health, max_health)
	
	# Load flash duration from constants
	var flash_duration = ConstantsManager.get_constant("ui", "damage_flash_duration", 0.2)
	
	# Visual feedback
	sprite.modulate = Color.RED
	var tween = create_tween()
	tween.tween_property(sprite, "modulate", Color.WHITE, flash_duration)
	
	if current_health <= 0:
		tower_destroyed.emit()
		die()

func die():
	# Disable all processing
	set_process(false)
	set_physics_process(false)
	set_process_input(false)

func reset_tower():
	max_health = GameManager.tower_max_health
	current_health = max_health
	health_changed.emit(current_health, max_health)
	update_fire_rate()
	
	# Reset shooting state
	shoot_timer.stop()
	can_shoot = true
	
	# Reset to default projectile (homing if unlocked)
	if PersistentUpgradeManager.is_unlocked("unlock_homing"):
		set_projectile_type_homing()
	else:
		set_projectile_type_linear()
	
	# Re-enable processing
	set_process(true)
	set_physics_process(true)
	set_process_input(true)

# === PROJECTILE TYPE SETTERS ===

func set_projectile_type_linear():
	current_projectile_data = ProjectileData.create_basic()
	current_projectile_data.color = get_color_from_constants("linear")

func set_projectile_type_sine_wave(amplitude: float = 0.0, frequency: float = 0.0):
	current_projectile_data = ProjectileData.create_sine_wave(amplitude, frequency)
	current_projectile_data.color = get_color_from_constants("sine_wave")

func set_projectile_type_cosine_wave(amplitude: float = 0.0, frequency: float = 0.0):
	current_projectile_data = ProjectileData.new(1, 0.0, ProjectileData.TrajectoryType.COSINE_WAVE)
	if amplitude > 0:
		current_projectile_data.wave_amplitude = amplitude
	if frequency > 0:
		current_projectile_data.wave_frequency = frequency
	current_projectile_data.color = get_color_from_constants("cosine_wave")

func set_projectile_type_spiral(spiral_speed: float = 0.0):
	current_projectile_data = ProjectileData.new(1, 0.0, ProjectileData.TrajectoryType.SPIRAL)
	if spiral_speed > 0:
		current_projectile_data.spiral_rate = spiral_speed
	current_projectile_data.color = get_color_from_constants("spiral")

func set_projectile_type_homing(homing_str: float = 0.0):
	current_projectile_data = ProjectileData.create_homing(homing_str)
	current_projectile_data.color = get_color_from_constants("homing")

func set_projectile_type_parabola():
	current_projectile_data = ProjectileData.new(1, 0.0, ProjectileData.TrajectoryType.PARABOLA)
	current_projectile_data.color = get_color_from_constants("parabola")

func set_projectile_type_zigzag(angle: float = 0.0):
	current_projectile_data = ProjectileData.new(1, 0.0, ProjectileData.TrajectoryType.ZIGZAG)
	if angle > 0:
		current_projectile_data.zigzag_angle = angle
	current_projectile_data.color = get_color_from_constants("zigzag")

func set_projectile_type_accelerating(accel: float = 0.0):
	current_projectile_data = ProjectileData.create_accelerating(accel)
	current_projectile_data.color = get_color_from_constants("accelerating")

func set_projectile_type_decelerating(decel: float = 0.0):
	current_projectile_data = ProjectileData.new(1, 0.0, ProjectileData.TrajectoryType.LINEAR, ProjectileData.SpeedType.DECELERATING)
	if decel > 0:
		current_projectile_data.acceleration = decel
	current_projectile_data.color = get_color_from_constants("decelerating")

func set_projectile_type_pulsing():
	current_projectile_data = ProjectileData.new(1, 0.0, ProjectileData.TrajectoryType.LINEAR, ProjectileData.SpeedType.PULSING)
	current_projectile_data.color = get_color_from_constants("pulsing")

# Set custom projectile data
func set_projectile_data(data: ProjectileData):
	current_projectile_data = data

# Helper to load colors from constants
func get_color_from_constants(color_name: String) -> Color:
	var color_array = ConstantsManager.get_constant("projectile_colors", color_name, [1.0, 1.0, 0.0, 1.0])
	if color_array is Array and color_array.size() >= 4:
		return Color(color_array[0], color_array[1], color_array[2], color_array[3])
	return Color.YELLOW  # Fallback
