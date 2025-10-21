# Enemy System Documentation

## Overview
The game now uses a JSON-based enemy system that allows you to create and configure different enemy types without coding.

## Enemy Data Structure

Enemies are defined in JSON files located in `data/enemies/`.

### JSON Schema

```json
{
	"name": "Enemy Name",
	"health": 2,
	"speed": 50.0,
	"attack_damage": 1,
	"attack_cooldown": 1.0,
	"souls_worth": 1,
	"shape": "circle",
	"size": 15.0,
	"color": {
		"r": 1.0,
		"g": 0.2,
		"b": 0.2,
		"a": 1.0
	},
	"death_sound": "",
	"description": "Enemy description"
}
```

### Property Descriptions

| Property | Type | Description |
|----------|------|-------------|
| `name` | String | Display name of the enemy |
| `health` | Integer | Hit points (how many hits to kill) |
| `speed` | Float | Movement speed in pixels/second |
| `attack_damage` | Integer | Damage dealt to tower per attack |
| `attack_cooldown` | Float | Seconds between attacks |
| `souls_worth` | Integer | Number of souls awarded when killed |
| `shape` | String | Visual shape: "circle", "square", "triangle", "hexagon" |
| `size` | Float | Size of the enemy in pixels (radius/half-width) |
| `color` | Object | RGBA color values (0.0 to 1.0) |
| `death_sound` | String | Path to death sound (empty for now) |
| `description` | String | Flavor text or notes |

## Included Enemy Types

### 1. Grunt (`grunt.json`)
- **Role**: Basic balanced enemy
- **Health**: 2
- **Speed**: 50
- **Damage**: 1
- **Souls**: 1
- **Shape**: Red circle
- **Strategy**: Standard threat, appears in all waves

### 2. Runner (`runner.json`)
- **Role**: Fast but fragile
- **Health**: 1
- **Speed**: 100
- **Damage**: 1
- **Souls**: 1
- **Shape**: Orange triangle
- **Strategy**: Rushes tower quickly, easy to kill

### 3. Tank (`tank.json`)
- **Role**: Slow but tough
- **Health**: 5
- **Speed**: 30
- **Damage**: 2
- **Souls**: 3
- **Shape**: Dark red square
- **Strategy**: High HP and damage, worth more souls

### 4. Swarm (`swarm.json`)
- **Role**: Fast attacker
- **Health**: 1
- **Speed**: 70
- **Damage**: 1 (attacks every 0.5s)
- **Souls**: 1
- **Shape**: Purple hexagon
- **Strategy**: Rapid attacks, moderate speed

## Wave Progression

Enemies are introduced gradually:

- **Wave 1-2**: Only Grunts
- **Wave 3-4**: Grunts + Runners
- **Wave 5-7**: Grunts + Runners + Swarms
- **Wave 8+**: All enemies including Tanks

## Speed Scaling

All enemies get **5% faster per wave**:
- Wave 1: 100% speed
- Wave 2: 105% speed
- Wave 3: 110% speed
- Wave 10: 145% speed

This is configurable in `level_manager.gd`:
```gdscript
@export var speed_increase_per_wave: float = 5.0
```

## Creating New Enemies

### Step 1: Create JSON File

Create a new `.json` file in `data/enemies/` with any name:

```json
{
	"name": "Specter",
	"health": 1,
	"speed": 120.0,
	"attack_damage": 1,
	"attack_cooldown": 1.0,
	"souls_worth": 2,
	"shape": "hexagon",
	"size": 12.0,
	"color": {
		"r": 0.5,
		"g": 0.5,
		"b": 1.0,
		"a": 0.7
	},
	"death_sound": "",
	"description": "Very fast ghost-like enemy"
}
```

### Step 2: Add to Wave Spawning (Optional)

Edit `level_manager.gd` in the `get_enemy_type_for_wave()` function:

```gdscript
func get_enemy_type_for_wave() -> String:
	var available_enemies = []
	
	if current_wave <= 2:
		available_enemies = ["grunt"]
	elif current_wave <= 5:
		available_enemies = ["grunt", "runner"]
	elif current_wave <= 10:
		available_enemies = ["grunt", "runner", "swarm", "specter"]  # Add here
	else:
		available_enemies = ["grunt", "runner", "swarm", "tank", "specter"]
	
	return available_enemies[randi() % available_enemies.size()]
```

### Step 3: Test

The enemy will automatically load on game start!

## Available Shapes

Currently supported shapes:
- **circle**: Round enemy (default)
- **square**: Rectangular enemy
- **triangle**: Triangular enemy
- **hexagon**: Six-sided enemy

All shapes use placeholder colored sprites. Replace with actual sprites later.

## Color Values

Colors use RGBA format with values from 0.0 to 1.0:

```json
"color": {
	"r": 1.0,    // Red: 0.0 = none, 1.0 = full
	"g": 0.5,    // Green
	"b": 0.2,    // Blue
	"a": 1.0     // Alpha (transparency): 0.0 = invisible, 1.0 = opaque
}
```

Common colors:
- Red: `{"r": 1.0, "g": 0.0, "b": 0.0, "a": 1.0}`
- Green: `{"r": 0.0, "g": 1.0, "b": 0.0, "a": 1.0}`
- Blue: `{"r": 0.0, "g": 0.0, "b": 1.0, "a": 1.0}`
- Yellow: `{"r": 1.0, "g": 1.0, "b": 0.0, "a": 1.0}`
- Purple: `{"r": 0.8, "g": 0.2, "b": 0.8, "a": 1.0}`
- Orange: `{"r": 1.0, "g": 0.6, "b": 0.0, "a": 1.0}`

## System Architecture

```
EnemyManager (Autoload)
    ↓ Loads all JSON files on startup
    ↓
EnemyData (Class)
    ↓ Stores enemy properties
    ↓
Enemy (Node)
    ↓ Uses EnemyData to configure itself
    ↓
Level Manager
    ↓ Spawns enemies with appropriate data
```

## Files

- `autoload/enemy_manager.gd` - Loads and manages enemy types
- `scripts/enemy_data.gd` - Enemy data class
- `scripts/enemy.gd` - Enemy behavior (updated)
- `data/enemies/*.json` - Enemy definitions

## Future Enhancements

- Sound effects for death
- Special abilities per enemy type
- Boss enemies with unique mechanics
- Enemy spawn animations
- Death particle effects
- Custom sprites per enemy type
