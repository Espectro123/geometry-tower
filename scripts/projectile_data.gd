extends Resource
class_name ProjectileData

# Projectile behavior types
enum TrajectoryType {
	LINEAR,        # Straight line
	SINE_WAVE,     # Sine wave pattern
	COSINE_WAVE,   # Cosine wave pattern
	SPIRAL,        # Spiral outward
	HOMING,        # Follows nearest enemy
	PARABOLA,      # Arc trajectory
	ZIGZAG         # Zigzag pattern
}

enum SpeedType {
	CONSTANT,      # Fixed speed
	ACCELERATING,  # Speeds up over time
	DECELERATING,  # Slows down over time
	PULSING        # Alternates fast/slow
}

# Basic properties
var damage: int = 1
var base_speed: float = 400.0
var lifetime: float = 3.0

# Trajectory settings
var trajectory_type: TrajectoryType = TrajectoryType.LINEAR
var speed_type: SpeedType = SpeedType.CONSTANT

# Trajectory-specific parameters (loaded from constants)
var wave_amplitude: float = 50.0
var wave_frequency: float = 3.0
var spiral_rate: float = 100.0
var homing_strength: float = 5.0
var acceleration: float = 100.0
var zigzag_angle: float = 30.0

# Visual
var color: Color = Color.YELLOW
var size: float = 5.0
var trail_enabled: bool = false

func _init(
	p_damage: int = 1,
	p_speed: float = 0.0,
	p_trajectory: TrajectoryType = TrajectoryType.LINEAR,
	p_speed_type: SpeedType = SpeedType.CONSTANT
):
	damage = p_damage
	
	# Load defaults from constants
	base_speed = p_speed if p_speed > 0 else ConstantsManager.get_constant("projectile", "default_speed", 400.0)
	lifetime = ConstantsManager.get_constant("projectile", "default_lifetime", 3.0)
	size = ConstantsManager.get_constant("projectile", "default_size", 5.0)
	
	# Load trajectory parameters from constants
	wave_amplitude = ConstantsManager.get_constant("projectile_trajectory", "wave_amplitude_default", 50.0)
	wave_frequency = ConstantsManager.get_constant("projectile_trajectory", "wave_frequency_default", 3.0)
	spiral_rate = ConstantsManager.get_constant("projectile_trajectory", "spiral_rate_default", 100.0)
	homing_strength = ConstantsManager.get_constant("projectile_trajectory", "homing_strength_default", 5.0)
	acceleration = ConstantsManager.get_constant("projectile_trajectory", "acceleration_default", 100.0)
	zigzag_angle = ConstantsManager.get_constant("projectile_trajectory", "zigzag_angle_default", 30.0)
	
	trajectory_type = p_trajectory
	speed_type = p_speed_type

# Create a basic projectile
static func create_basic() -> ProjectileData:
	return ProjectileData.new(1, 0.0, TrajectoryType.LINEAR, SpeedType.CONSTANT)

# Create a sine wave projectile
static func create_sine_wave(amplitude: float = 0.0, frequency: float = 0.0) -> ProjectileData:
	var proj = ProjectileData.new(1, 0.0, TrajectoryType.SINE_WAVE, SpeedType.CONSTANT)
	if amplitude > 0:
		proj.wave_amplitude = amplitude
	if frequency > 0:
		proj.wave_frequency = frequency
	return proj

# Create a homing projectile
static func create_homing(homing_str: float = 0.0) -> ProjectileData:
	var proj = ProjectileData.new(1, 0.0, TrajectoryType.HOMING, SpeedType.CONSTANT)
	if homing_str > 0:
		proj.homing_strength = homing_str
	return proj

# Create an accelerating projectile
static func create_accelerating(accel: float = 0.0) -> ProjectileData:
	var proj = ProjectileData.new(1, 0.0, TrajectoryType.LINEAR, SpeedType.ACCELERATING)
	if accel > 0:
		proj.acceleration = accel
	return proj

# Duplicate this projectile data
func duplicate_data() -> ProjectileData:
	var copy = ProjectileData.new(damage, base_speed, trajectory_type, speed_type)
	copy.lifetime = lifetime
	copy.wave_amplitude = wave_amplitude
	copy.wave_frequency = wave_frequency
	copy.spiral_rate = spiral_rate
	copy.homing_strength = homing_strength
	copy.acceleration = acceleration
	copy.zigzag_angle = zigzag_angle
	copy.color = color
	copy.size = size
	copy.trail_enabled = trail_enabled
	return copy
