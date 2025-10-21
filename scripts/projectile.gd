extends Area2D

var damage: int = 1
var direction: Vector2
var projectile_data: ProjectileData = null

# Movement variables
var current_speed: float = 400.0
var base_speed: float = 400.0
var lifetime: float = 3.0

# Trajectory tracking
var time_alive: float = 0.0
var distance_traveled: float = 0.0
var origin_position: Vector2  # Tower position (origin for trajectory calculations)
var initial_direction: Vector2  # Starting direction

# Homing variables
var target_enemy: Node2D = null

# Constants loaded from ConstantsManager
var sprite_base_scale: float
var wave_frequency_multiplier: float
var deceleration_min_speed: float
var pulsing_frequency: float
var pulsing_amplitude: float
var zigzag_period: float
var parabola_gravity: float
var spiral_rotation_speed: float

@onready var lifetime_timer = $LifetimeTimer
@onready var sprite = $Sprite2D

func _ready():
	# Load constants
	sprite_base_scale = ConstantsManager.get_constant("projectile", "sprite_base_scale", 10.0)
	wave_frequency_multiplier = ConstantsManager.get_constant("projectile_trajectory", "wave_frequency_multiplier", 0.1)
	deceleration_min_speed = ConstantsManager.get_constant("projectile_trajectory", "deceleration_min_speed", 50.0)
	pulsing_frequency = ConstantsManager.get_constant("projectile_trajectory", "pulsing_frequency", 5.0)
	pulsing_amplitude = ConstantsManager.get_constant("projectile_trajectory", "pulsing_amplitude", 0.5)
	zigzag_period = ConstantsManager.get_constant("projectile_trajectory", "zigzag_period", 0.3)
	parabola_gravity = ConstantsManager.get_constant("projectile_trajectory", "parabola_gravity_strength", 200.0)
	spiral_rotation_speed = ConstantsManager.get_constant("projectile_trajectory", "spiral_rotation_speed", 5.0)
	
	# Load default constants if no projectile_data provided
	if projectile_data == null:
		projectile_data = ProjectileData.create_basic()
		base_speed = ConstantsManager.get_constant("projectile", "default_speed", 400.0)
		lifetime = ConstantsManager.get_constant("projectile", "default_lifetime", 3.0)
	else:
		base_speed = projectile_data.base_speed
		lifetime = projectile_data.lifetime
		damage = projectile_data.damage
		
		# Apply visual settings
		sprite.modulate = projectile_data.color
		# Use constants for sprite scaling
		var size_multiplier = projectile_data.size / ConstantsManager.get_constant("projectile", "default_size", 5.0)
		sprite.scale = Vector2(sprite_base_scale * size_multiplier, sprite_base_scale * size_multiplier)
	
	current_speed = base_speed
	direction = Vector2.RIGHT.rotated(rotation)
	initial_direction = direction
	origin_position = global_position
	
	lifetime_timer.wait_time = lifetime
	lifetime_timer.timeout.connect(_on_lifetime_timeout)
	lifetime_timer.start()
	
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)
	
	# For homing projectiles, find initial target
	if projectile_data and projectile_data.trajectory_type == ProjectileData.TrajectoryType.HOMING:
		find_nearest_enemy()

func _physics_process(delta):
	time_alive += delta
	
	# Update speed based on speed type
	update_speed(delta)
	
	# Calculate movement based on trajectory type
	var movement = calculate_trajectory_movement(delta)
	
	# Apply movement
	global_position += movement
	distance_traveled += movement.length()
	
	# Update rotation to face movement direction
	if movement.length() > 0:
		rotation = movement.angle()

func update_speed(delta: float):
	if projectile_data == null:
		return
	
	match projectile_data.speed_type:
		ProjectileData.SpeedType.CONSTANT:
			current_speed = base_speed
		
		ProjectileData.SpeedType.ACCELERATING:
			current_speed += projectile_data.acceleration * delta
		
		ProjectileData.SpeedType.DECELERATING:
			current_speed = max(deceleration_min_speed, current_speed - projectile_data.acceleration * delta)
		
		ProjectileData.SpeedType.PULSING:
			# Use constants for pulsing behavior
			var pulse = sin(time_alive * pulsing_frequency) * pulsing_amplitude + 1.0
			current_speed = base_speed * pulse

func calculate_trajectory_movement(delta: float) -> Vector2:
	if projectile_data == null:
		# Default linear movement
		return direction * base_speed * delta
	
	match projectile_data.trajectory_type:
		ProjectileData.TrajectoryType.LINEAR:
			return calculate_linear_movement(delta)
		
		ProjectileData.TrajectoryType.SINE_WAVE:
			return calculate_sine_wave_movement(delta)
		
		ProjectileData.TrajectoryType.COSINE_WAVE:
			return calculate_cosine_wave_movement(delta)
		
		ProjectileData.TrajectoryType.SPIRAL:
			return calculate_spiral_movement(delta)
		
		ProjectileData.TrajectoryType.HOMING:
			return calculate_homing_movement(delta)
		
		ProjectileData.TrajectoryType.PARABOLA:
			return calculate_parabola_movement(delta)
		
		ProjectileData.TrajectoryType.ZIGZAG:
			return calculate_zigzag_movement(delta)
	
	# Fallback
	return direction * current_speed * delta

# === TRAJECTORY CALCULATIONS ===

func calculate_linear_movement(delta: float) -> Vector2:
	return direction * current_speed * delta

func calculate_sine_wave_movement(delta: float) -> Vector2:
	# Move forward in initial direction
	var forward_movement = initial_direction * current_speed * delta
	
	# Calculate perpendicular offset using sine wave
	var perpendicular = Vector2(-initial_direction.y, initial_direction.x)
	var wave_offset = sin(distance_traveled * projectile_data.wave_frequency * wave_frequency_multiplier) * projectile_data.wave_amplitude
	var perpendicular_movement = perpendicular * wave_offset * delta
	
	return forward_movement + perpendicular_movement

func calculate_cosine_wave_movement(delta: float) -> Vector2:
	# Similar to sine but uses cosine
	var forward_movement = initial_direction * current_speed * delta
	
	var perpendicular = Vector2(-initial_direction.y, initial_direction.x)
	var wave_offset = cos(distance_traveled * projectile_data.wave_frequency * wave_frequency_multiplier) * projectile_data.wave_amplitude
	var perpendicular_movement = perpendicular * wave_offset * delta
	
	return forward_movement + perpendicular_movement

func calculate_spiral_movement(delta: float) -> Vector2:
	# Spiral outward from origin using constants
	var angle = time_alive * spiral_rotation_speed
	var radius = time_alive * projectile_data.spiral_rate
	
	# Calculate position on spiral
	var spiral_pos = origin_position + Vector2(
		cos(angle) * radius,
		sin(angle) * radius
	)
	
	# Move toward spiral position
	var target_dir = (spiral_pos - global_position).normalized()
	return target_dir * current_speed * delta

func calculate_homing_movement(delta: float) -> Vector2:
	# Find or update target
	if target_enemy == null or not is_instance_valid(target_enemy):
		find_nearest_enemy()
	
	if target_enemy != null and is_instance_valid(target_enemy):
		# Steer toward target
		var target_direction = (target_enemy.global_position - global_position).normalized()
		
		# Blend between current direction and target direction
		var steering_strength = projectile_data.homing_strength * delta
		direction = direction.lerp(target_direction, steering_strength).normalized()
	
	return direction * current_speed * delta

func calculate_parabola_movement(delta: float) -> Vector2:
	# Parabolic arc using constant for gravity
	var forward_movement = initial_direction * current_speed * delta
	
	# Add gravity-like downward force
	var gravity_direction = Vector2(0, 1)  # Downward
	var gravity_strength = parabola_gravity * time_alive
	var gravity_movement = gravity_direction * gravity_strength * delta
	
	return forward_movement + gravity_movement

func calculate_zigzag_movement(delta: float) -> Vector2:
	# Zigzag pattern using constant for period
	var zigzag_phase = int(time_alive / zigzag_period) % 2
	
	# Alternate between left and right
	var angle_offset = deg_to_rad(projectile_data.zigzag_angle)
	if zigzag_phase == 0:
		angle_offset = -angle_offset
	
	var zigzag_direction = initial_direction.rotated(angle_offset)
	return zigzag_direction * current_speed * delta

# === HELPER FUNCTIONS ===

func find_nearest_enemy():
	var enemies = get_tree().get_nodes_in_group("enemies")
	if enemies.size() == 0:
		target_enemy = null
		return
	
	var nearest: Node2D = null
	var nearest_distance = INF
	
	for enemy in enemies:
		if enemy is Node2D:
			var dist = global_position.distance_to(enemy.global_position)
			if dist < nearest_distance:
				nearest_distance = dist
				nearest = enemy
	
	target_enemy = nearest

# === COLLISION HANDLING ===

func _on_body_entered(body: Node2D):
	if body.is_in_group("enemies"):
		body.take_damage(damage)
		queue_free()

func _on_area_entered(area: Area2D):
	if area.is_in_group("enemies"):
		if area.has_method("take_damage"):
			area.take_damage(damage)
		queue_free()

func _on_lifetime_timeout():
	queue_free()

# === INITIALIZATION ===

func initialize_with_data(data: ProjectileData):
	projectile_data = data
