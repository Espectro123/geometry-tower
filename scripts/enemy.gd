extends CharacterBody2D

signal enemy_died()

var enemy_data: EnemyData = null
var current_health: int
var tower: Node2D = null
var can_attack: bool = true
var is_attacking: bool = false

# Load from constants
var circle_segments: int

@onready var visual_node = $VisualNode
@onready var collision_shape = $CollisionShape2D
@onready var attack_timer = $AttackTimer
@onready var detection_area = $DetectionArea

func _ready():
	# Load constants
	circle_segments = ConstantsManager.get_constant("enemy", "circle_segments", 32)
	
	add_to_group("enemies")
	
	if enemy_data == null:
		push_error("Enemy spawned without data!")
		queue_free()
		return
	
	# Initialize from enemy data
	current_health = enemy_data.health
	
	# Setup visuals based on shape
	setup_visuals()
	
	# Setup attack timer
	attack_timer.wait_time = enemy_data.attack_cooldown
	attack_timer.timeout.connect(_on_attack_timer_timeout)
	
	detection_area.body_entered.connect(_on_detection_area_entered)
	detection_area.body_exited.connect(_on_detection_area_exited)

func setup_visuals():
	# Clear any existing children in visual node
	for child in visual_node.get_children():
		child.queue_free()
	
	# Create the appropriate shape
	var polygon = Polygon2D.new()
	polygon.color = enemy_data.color
	
	match enemy_data.shape.to_lower():
		"circle":
			create_circle_polygon(polygon)
		"square":
			create_square_polygon(polygon)
		"triangle":
			create_triangle_polygon(polygon)
		"hexagon":
			create_hexagon_polygon(polygon)
		_:
			create_circle_polygon(polygon)
	
	visual_node.add_child(polygon)
	
	# Update collision shape to match size
	if collision_shape.shape is CircleShape2D:
		collision_shape.shape.radius = enemy_data.size

func create_circle_polygon(polygon: Polygon2D):
	var points = PackedVector2Array()
	for i in range(circle_segments):
		var angle = (i * TAU) / circle_segments
		points.append(Vector2(
			cos(angle) * enemy_data.size,
			sin(angle) * enemy_data.size
		))
	polygon.polygon = points

func create_square_polygon(polygon: Polygon2D):
	var half_size = enemy_data.size
	polygon.polygon = PackedVector2Array([
		Vector2(-half_size, -half_size),
		Vector2(half_size, -half_size),
		Vector2(half_size, half_size),
		Vector2(-half_size, half_size)
	])

func create_triangle_polygon(polygon: Polygon2D):
	var size = enemy_data.size
	# Triangle pointing to the right (forward direction)
	polygon.polygon = PackedVector2Array([
		Vector2(size * 1.2, 0),        # Right point (forward)
		Vector2(-size * 0.6, size),    # Bottom left
		Vector2(-size * 0.6, -size)    # Top left
	])

func create_hexagon_polygon(polygon: Polygon2D):
	var points = PackedVector2Array()
	for i in range(6):
		var angle = (i * TAU) / 6
		points.append(Vector2(
			cos(angle) * enemy_data.size,
			sin(angle) * enemy_data.size
		))
	polygon.polygon = points

func _physics_process(delta):
	if tower and is_instance_valid(tower):
		if is_attacking:
			# Stop moving and attack
			velocity = Vector2.ZERO
			if can_attack:
				attack_tower()
		else:
			# Move toward tower
			var direction = (tower.global_position - global_position).normalized()
			velocity = direction * enemy_data.speed
			look_at(tower.global_position)
		
		move_and_slide()

func _on_detection_area_entered(body: Node2D):
	if body.is_in_group("tower"):
		tower = body
		is_attacking = true

func _on_detection_area_exited(body: Node2D):
	if body == tower:
		is_attacking = false

func attack_tower():
	if tower and tower.has_method("take_damage"):
		tower.take_damage(enemy_data.attack_damage)
		can_attack = false
		attack_timer.start()

func _on_attack_timer_timeout():
	can_attack = true

func take_damage(amount: int):
	current_health -= amount
	
	# Load flash duration from constants
	var flash_duration = ConstantsManager.get_constant("visual", "enemy_damage_flash_duration", 0.2)
	
	# Visual feedback - flash white
	for child in visual_node.get_children():
		if child is Polygon2D:
			child.color = Color.WHITE
			var tween = create_tween()
			tween.tween_property(child, "color", enemy_data.color, flash_duration)
	
	if current_health <= 0:
		die()

func die():
	# Award souls based on enemy worth
	for i in range(enemy_data.souls_worth):
		GameManager.add_soul()
	
	# Play death sound if specified
	if enemy_data.death_sound != "":
		play_death_sound()
	
	# CRITICAL FIX: Remove from group IMMEDIATELY before queue_free
	# This ensures wave completion check doesn't count this enemy
	remove_from_group("enemies")
	
	# Disable processing so enemy stops moving/attacking immediately
	set_physics_process(false)
	set_process(false)
	
	# Hide visually
	hide()
	
	# Emit signal for level manager
	enemy_died.emit()
	
	# Queue for deletion
	queue_free()

func play_death_sound():
	# TODO: Implement sound playing when audio is added
	pass

func set_tower_target(target: Node2D):
	tower = target

func initialize_with_data(data: EnemyData):
	enemy_data = data
