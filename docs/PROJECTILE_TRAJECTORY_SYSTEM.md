# Projectile Trajectory System 🎯

## Overview

A flexible projectile system that supports multiple trajectory types and speed profiles. Projectiles can follow straight lines, sine waves, spiral patterns, home in on enemies, and more!

---

## 🎨 **Features**

### **Trajectory Types:**
1. **LINEAR** - Straight line (default)
2. **SINE_WAVE** - Follows sin(x) pattern
3. **COSINE_WAVE** - Follows cos(x) pattern  
4. **SPIRAL** - Spirals outward from origin
5. **HOMING** - Tracks and follows nearest enemy
6. **PARABOLA** - Arc trajectory (like thrown object)
7. **ZIGZAG** - Alternating left-right pattern

### **Speed Types:**
1. **CONSTANT** - Fixed speed (default)
2. **ACCELERATING** - Speeds up over time
3. **DECELERATING** - Slows down over time
4. **PULSING** - Alternates between fast and slow

---

## 📐 **How It Works**

### **Origin-Based Calculations:**
- Tower position is stored as `origin_position`
- All trajectory calculations use tower as (0, 0)
- Distance traveled (`distance_traveled`) acts as X coordinate
- Perpendicular offsets create Y coordinate variations

### **Sine Wave Example:**
```gdscript
func calculate_sine_wave_movement(delta: float) -> Vector2:
    # Move forward in initial direction
    var forward_movement = initial_direction * current_speed * delta
    
    # Calculate perpendicular offset using sine wave
    var perpendicular = Vector2(-initial_direction.y, initial_direction.x)
    var wave_offset = sin(distance_traveled * wave_frequency * 0.1) * wave_amplitude
    var perpendicular_movement = perpendicular * wave_offset * delta
    
    return forward_movement + perpendicular_movement
```

**Breakdown:**
- `distance_traveled` = X axis (distance from tower)
- `sin(distance_traveled * frequency)` = Wave pattern
- `wave_amplitude` = How far from center line
- `perpendicular` = Direction perpendicular to initial aim

---

## 🎮 **Quick Testing**

### **Keyboard Controls (Testing Only):**
- **1** - Linear (straight)
- **2** - Sine Wave
- **3** - Homing
- **4** - Spiral
- **5** - Zigzag
- **6** - Accelerating

Press these keys while in-game to switch projectile types instantly!

---

## 💻 **Code Structure**

### **Files Created/Modified:**

#### **1. `scripts/projectile_data.gd` (NEW)**
Resource class that defines projectile behavior:
```gdscript
class_name ProjectileData

enum TrajectoryType { LINEAR, SINE_WAVE, COSINE_WAVE, SPIRAL, HOMING, PARABOLA, ZIGZAG }
enum SpeedType { CONSTANT, ACCELERATING, DECELERATING, PULSING }

var damage: int
var base_speed: float
var trajectory_type: TrajectoryType
var speed_type: SpeedType
var wave_amplitude: float
var wave_frequency: float
// ... and more parameters
```

#### **2. `scripts/projectile.gd` (UPDATED)**
Handles projectile movement and trajectory calculations:
- `calculate_trajectory_movement()` - Main trajectory dispatcher
- `calculate_sine_wave_movement()` - Sine wave logic
- `calculate_homing_movement()` - Homing logic
- etc. for each trajectory type

#### **3. `scripts/tower.gd` (UPDATED)**
Tower creates projectiles with specific types:
- `set_projectile_type_linear()`
- `set_projectile_type_sine_wave()`
- `set_projectile_type_homing()`
- etc. for each type

---

## 📊 **Trajectory Parameters**

### **Sine/Cosine Wave:**
```gdscript
var wave_amplitude: float = 50.0    # Distance from center line (pixels)
var wave_frequency: float = 3.0     # Waves per second
```
- **Low amplitude** (20-30) = Gentle curves
- **High amplitude** (80-100) = Dramatic waves
- **Low frequency** (1-2) = Wide waves
- **High frequency** (5-8) = Tight waves

### **Spiral:**
```gdscript
var spiral_rate: float = 100.0       # Expansion speed (pixels/second)
var wave_frequency: float = 5.0      # Rotation speed (radians/second)
```
- **Slow spiral_rate** (50) = Tight spiral
- **Fast spiral_rate** (200) = Wide spiral

### **Homing:**
```gdscript
var homing_strength: float = 5.0     # Turn rate (0-10)
```
- **Low strength** (1-3) = Gentle curving
- **High strength** (7-10) = Sharp turning

### **Zigzag:**
```gdscript
var zigzag_angle: float = 30.0       # Deviation angle (degrees)
```
- Period: 0.3 seconds per direction change

### **Speed Profiles:**
```gdscript
var acceleration: float = 100.0      # Speed change rate (pixels/s²)
```
- **Accelerating**: Starts slow, gets fast
- **Decelerating**: Starts fast, gets slow
- **Pulsing**: Oscillates between 50%-150% base speed

---

## 🎨 **Visual Customization**

```gdscript
var color: Color = Color.YELLOW      # Projectile color
var size: float = 5.0                # Projectile size (sprite scale)
var trail_enabled: bool = false      # Trail effect (future feature)
```

**Default Colors by Type:**
- Linear: Yellow
- Sine Wave: Cyan
- Homing: Red
- Spiral: Magenta
- Zigzag: Green
- Accelerating: White

---

## 🔧 **Usage Examples**

### **Example 1: Create Sine Wave Projectile**
```gdscript
# In tower or upgrade system:
func set_sine_wave_projectile():
    var proj_data = ProjectileData.create_sine_wave(60.0, 4.0)
    tower.set_projectile_data(proj_data)
```

### **Example 2: Create Custom Trajectory**
```gdscript
# Create a fast, spiraling, accelerating projectile:
var proj_data = ProjectileData.new()
proj_data.trajectory_type = ProjectileData.TrajectoryType.SPIRAL
proj_data.speed_type = ProjectileData.SpeedType.ACCELERATING
proj_data.base_speed = 300.0
proj_data.spiral_rate = 150.0
proj_data.acceleration = 200.0
proj_data.color = Color.PURPLE

tower.set_projectile_data(proj_data)
```

### **Example 3: Create Homing Missiles**
```gdscript
var homing_missile = ProjectileData.create_homing(7.0)  # Strong homing
homing_missile.base_speed = 350.0
homing_missile.color = Color.RED
homing_missile.size = 8.0  # Larger projectile

tower.set_projectile_data(homing_missile)
```

---

## 🎮 **Integration with Upgrade System**

### **Future Implementation Ideas:**

#### **Projectile Type Upgrades:**
```gdscript
# In GameManager or new ProjectileManager:
var unlocked_trajectories: Array[ProjectileData.TrajectoryType] = [
    ProjectileData.TrajectoryType.LINEAR  # Start with basic
]

func unlock_trajectory(type: ProjectileData.TrajectoryType):
    if type not in unlocked_trajectories:
        unlocked_trajectories.append(type)

func upgrade_wave_amplitude():
    # Increase wave amplitude for sine/cosine
    current_projectile_data.wave_amplitude += 10.0

func upgrade_homing_strength():
    # Make homing more effective
    current_projectile_data.homing_strength += 1.0
```

#### **Upgrade Menu Integration:**
```
[Unlock Sine Wave - 20 Souls]
[Unlock Homing - 30 Souls]
[Upgrade Wave Size (+10px) - 10 Souls]
[Upgrade Homing Strength (+1) - 15 Souls]
```

---

## 📐 **Math Behind Trajectories**

### **Sine Wave Formula:**
```
position_x = distance_traveled
position_y = amplitude * sin(distance_traveled * frequency)
```
- Creates smooth oscillating pattern
- Tower origin is always (0, 0)

### **Spiral Formula:**
```
angle = time * rotation_speed
radius = time * expansion_speed
position_x = radius * cos(angle)
position_y = radius * sin(angle)
```
- Combines circular motion with outward expansion

### **Homing Formula:**
```
target_direction = normalize(enemy_position - projectile_position)
new_direction = lerp(current_direction, target_direction, homing_strength)
```
- Smoothly steers toward target
- Higher strength = sharper turns

---

## 🧪 **Testing Checklist**

### **Test Each Trajectory:**
- [ ] Linear - Straight line
- [ ] Sine Wave - Smooth wave pattern
- [ ] Cosine Wave - Similar to sine, phase shifted
- [ ] Spiral - Spirals outward from tower
- [ ] Homing - Follows nearest enemy
- [ ] Parabola - Arcs downward
- [ ] Zigzag - Alternates left-right

### **Test Speed Types:**
- [ ] Constant - Fixed speed
- [ ] Accelerating - Speeds up noticeably
- [ ] Decelerating - Slows down over time
- [ ] Pulsing - Visible speed variations

### **Test Multi-Shot:**
- [ ] Multiple projectiles maintain their trajectories
- [ ] Each projectile follows same pattern
- [ ] Spread angle works with all trajectories

### **Test Edge Cases:**
- [ ] Homing when no enemies present
- [ ] Projectiles reaching lifetime limit
- [ ] Rapid trajectory switching
- [ ] Multi-shot with homing

---

## 🎯 **Performance Considerations**

### **Optimizations:**
1. **Homing target search** - Only searches once on spawn
2. **Math calculations** - Uses precomputed values where possible
3. **Vector operations** - Normalized vectors cached
4. **No collision** between projectiles

### **Performance Tips:**
- Limit homing projectiles (computationally expensive)
- Use object pooling for many projectiles (future)
- Sine/cosine waves are very efficient
- Linear is fastest (default)

---

## 🚀 **Future Enhancements**

### **Possible Additions:**

1. **Trail Effects**
```gdscript
var trail_enabled: bool = true
var trail_length: int = 10
var trail_color: Color = Color.WHITE
```

2. **Compound Trajectories**
```gdscript
# Spiral that also follows sine wave
var trajectory_modifiers: Array[TrajectoryType]
```

3. **Bounce/Ricochet**
```gdscript
var bounce_count: int = 3
var bounce_angle_variance: float = 10.0
```

4. **Split Projectiles**
```gdscript
var split_on_hit: bool = true
var split_count: int = 3
var split_trajectory: TrajectoryType
```

5. **Charged Shots**
```gdscript
var charge_multiplier: float = 1.0  # Hold to charge
var max_charge: float = 3.0
```

---

## 📚 **API Reference**

### **ProjectileData Class**

#### **Constructor:**
```gdscript
ProjectileData.new(damage: int, speed: float, trajectory: TrajectoryType, speed_type: SpeedType)
```

#### **Factory Methods:**
```gdscript
ProjectileData.create_basic() -> ProjectileData
ProjectileData.create_sine_wave(amplitude: float, frequency: float) -> ProjectileData
ProjectileData.create_homing(homing_strength: float) -> ProjectileData
ProjectileData.create_accelerating(acceleration: float) -> ProjectileData
```

#### **Methods:**
```gdscript
duplicate_data() -> ProjectileData  # Create a copy
```

### **Tower Methods**

```gdscript
# Set specific projectile types:
set_projectile_type_linear()
set_projectile_type_sine_wave(amplitude: float, frequency: float)
set_projectile_type_homing(homing_strength: float)
set_projectile_type_spiral(spiral_speed: float)
set_projectile_type_zigzag(angle: float)
set_projectile_type_accelerating(acceleration: float)

# Set custom projectile:
set_projectile_data(data: ProjectileData)
```

### **Projectile Methods**

```gdscript
initialize_with_data(data: ProjectileData)  # Set projectile behavior
calculate_trajectory_movement(delta: float) -> Vector2  # Get movement vector
find_nearest_enemy()  # Update homing target
```

---

## ✅ **Summary**

**New System Provides:**
- ✅ 7 trajectory types
- ✅ 4 speed profiles
- ✅ Easy to add new trajectories
- ✅ Origin-based math (tower as 0,0)
- ✅ Customizable parameters
- ✅ Visual distinction (colors)
- ✅ Testing hotkeys for quick iteration

**Math-Based Trajectories:**
- ✅ Sine/Cosine waves using distance as X
- ✅ Spiral using polar coordinates
- ✅ Parabola using gravity simulation
- ✅ Custom equations easily added

**Ready for gameplay and balancing!** 🎮✨
