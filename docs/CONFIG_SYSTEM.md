# JSON Game Configuration System

## Overview
The entire game difficulty and balance is now controlled by JSON configuration files! No code changes needed to adjust difficulty, enemy speeds, spawn rates, or upgrade costs.

## 📁 Configuration Files Location
```
data/config/
├── game_config.json     # Normal difficulty (DEFAULT)
├── easy_mode.json       # Easy difficulty
├── hard_mode.json       # Hard difficulty
└── insane_mode.json     # Extreme difficulty
```

## 🎮 How to Change Difficulty

### Method 1: Edit the Config File Path (Permanent)
In `autoload/config_manager.gd`, change line 6:
```gdscript
const CONFIG_FILE: String = "res://data/config/game_config.json"
```

Change to:
```gdscript
const CONFIG_FILE: String = "res://data/config/easy_mode.json"     # Easy
const CONFIG_FILE: String = "res://data/config/hard_mode.json"     # Hard
const CONFIG_FILE: String = "res://data/config/insane_mode.json"   # Insane
```

### Method 2: Runtime Switching (Advanced)
Call ConfigManager functions from code:
```gdscript
ConfigManager.load_easy_mode()
ConfigManager.load_normal_mode()
ConfigManager.load_hard_mode()
ConfigManager.load_insane_mode()
```

## 📋 JSON Configuration Schema

### Complete Example
```json
{
	"config_name": "Normal Mode",
	"description": "Balanced difficulty for normal gameplay",
	
	"spawn_settings": {
		"base_spawn_interval": 2.0,
		"spawn_speedup_per_wave": 0.05,
		"min_spawn_interval": 0.5,
		"base_enemy_count": 10,
		"enemy_count_increase_per_wave": 5
	},
	
	"enemy_settings": {
		"global_speed_multiplier": 1.0,
		"speed_increase_per_wave": 5.0
	},
	
	"upgrade_costs": {
		"health_upgrade_cost": 5,
		"damage_upgrade_cost": 5,
		"fire_rate_upgrade_cost": 7,
		"multi_shot_upgrade_cost": 10
	},
	
	"tower_settings": {
		"starting_health": 10
	}
}
```

## 🔧 Property Descriptions

### Basic Info
| Property | Type | Description |
|----------|------|-------------|
| `config_name` | String | Display name for this configuration |
| `description` | String | Description of the difficulty |

### Spawn Settings
| Property | Type | Default | Description |
|----------|------|---------|-------------|
| `base_spawn_interval` | Float | 2.0 | Time (seconds) between enemy spawns at wave 1 |
| `spawn_speedup_per_wave` | Float | 0.05 | How much faster spawns get per wave (0.05 = 5% faster) |
| `min_spawn_interval` | Float | 0.5 | Minimum spawn time (speed cap) |
| `base_enemy_count` | Int | 10 | Number of enemies in wave 1 |
| `enemy_count_increase_per_wave` | Int | 5 | How many more enemies each wave |

### Enemy Settings
| Property | Type | Default | Description |
|----------|------|---------|-------------|
| `global_speed_multiplier` | Float | 1.0 | Multiplier applied to ALL enemy speeds |
| `speed_increase_per_wave` | Float | 5.0 | % speed increase per wave for enemies |

### Upgrade Costs
| Property | Type | Default | Description |
|----------|------|---------|-------------|
| `health_upgrade_cost` | Int | 5 | Souls needed for health upgrade |
| `damage_upgrade_cost` | Int | 5 | Souls needed for damage upgrade |
| `fire_rate_upgrade_cost` | Int | 7 | Souls needed for fire rate upgrade |
| `multi_shot_upgrade_cost` | Int | 10 | Souls needed for multi-shot upgrade |

### Tower Settings
| Property | Type | Default | Description |
|----------|------|---------|-------------|
| `starting_health` | Int | 10 | Tower's initial health |

## 📊 Preset Difficulty Comparison

### Easy Mode
- **Spawn**: Slower (3s), gentle ramp, min 1s
- **Enemies**: 8 start, +3 per wave, 80% speed
- **Costs**: Cheaper (3-7 souls)
- **Tower**: 15 HP
- **Best For**: Learning, casual play

### Normal Mode (Default)
- **Spawn**: Standard (2s), moderate ramp, min 0.5s
- **Enemies**: 10 start, +5 per wave, 100% speed
- **Costs**: Balanced (5-10 souls)
- **Tower**: 10 HP
- **Best For**: Standard gameplay

### Hard Mode
- **Spawn**: Fast (1.5s), steep ramp, min 0.3s
- **Enemies**: 15 start, +7 per wave, 130% speed
- **Costs**: Expensive (7-15 souls)
- **Tower**: 8 HP
- **Best For**: Challenge seekers

### Insane Mode
- **Spawn**: Very fast (1s), extreme ramp, min 0.2s
- **Enemies**: 20 start, +10 per wave, 150% speed
- **Costs**: Very expensive (10-20 souls)
- **Tower**: 5 HP
- **Best For**: Masochists

## 🎯 How to Create Custom Difficulty

### Step 1: Copy Template
Copy `game_config.json` to a new file:
```
data/config/custom_mode.json
```

### Step 2: Edit Values
Adjust numbers to your liking:
```json
{
	"config_name": "My Custom Mode",
	"description": "Fast enemies, cheap upgrades!",
	
	"spawn_settings": {
		"base_spawn_interval": 1.5,
		"spawn_speedup_per_wave": 0.08,
		"min_spawn_interval": 0.3,
		"base_enemy_count": 12,
		"enemy_count_increase_per_wave": 6
	},
	
	"enemy_settings": {
		"global_speed_multiplier": 1.5,
		"speed_increase_per_wave": 8.0
	},
	
	"upgrade_costs": {
		"health_upgrade_cost": 3,
		"damage_upgrade_cost": 3,
		"fire_rate_upgrade_cost": 5,
		"multi_shot_upgrade_cost": 7
	},
	
	"tower_settings": {
		"starting_health": 20
	}
}
```

### Step 3: Load It
Change `CONFIG_FILE` in `config_manager.gd`:
```gdscript
const CONFIG_FILE: String = "res://data/config/custom_mode.json"
```

## 💡 Balance Tips

### Making it Easier:
- ⬆️ Increase `base_spawn_interval` (more time between spawns)
- ⬇️ Decrease `spawn_speedup_per_wave` (slower difficulty ramp)
- ⬆️ Increase `min_spawn_interval` (prevent extreme speed)
- ⬇️ Decrease `base_enemy_count` (fewer starting enemies)
- ⬇️ Decrease `enemy_count_increase_per_wave` (slower growth)
- ⬇️ Decrease `global_speed_multiplier` (slower enemies)
- ⬇️ Decrease upgrade costs (cheaper upgrades)
- ⬆️ Increase `starting_health` (more HP)

### Making it Harder:
- Do the opposite! 😈

## 🔄 How It Works Internally

### On Game Start:
1. **ConfigManager** loads on startup (autoload)
2. Reads JSON file from `CONFIG_FILE`
3. Parses into `GameConfig` object
4. Applies values to **GameManager** (upgrade costs, tower health)

### During Gameplay:
1. **LevelManager** reads config values in `_ready()`
2. Uses config for spawn intervals, enemy counts
3. Applies `global_speed_multiplier` to all enemy speeds
4. Updates enemy count each wave using `enemy_count_increase_per_wave`

### Architecture:
```
ConfigManager (Autoload)
    ↓ Loads JSON
GameConfig (Class)
    ↓ Stores values
GameManager + LevelManager
    ↓ Apply values
Game Difficulty
```

## 🐛 Debugging

The console will show:
```
=== Game Configuration: Normal Mode ===
Description: Balanced difficulty for normal gameplay
Spawn Interval: 2.00 -> 0.50 (speedup: 0.05 per wave)
Enemy Count: 10 + 5 per wave
Enemy Speed: 1.0x global, +5.0% per wave
Upgrade Costs: H=5 D=5 F=7 M=10
Tower Starting Health: 10
=====================================
Configuration applied to GameManager
Level Manager loaded config: Normal Mode
```

## 🚀 Future Enhancements

Possible additions:
- Difficulty selector in main menu
- Save/load player's preferred difficulty
- Dynamic difficulty adjustment based on performance
- Multiple config profiles
- Tower starting upgrades in config
- Soul multipliers in config
- Wave-specific overrides

## ✅ What You Can Now Control Without Code:

✅ Enemy spawn speed (per wave and globally)
✅ Enemy count (starting and growth)
✅ Enemy movement speed (global multiplier)
✅ All upgrade costs
✅ Tower starting health
✅ Difficulty progression curve

**Everything is data-driven!** 🎉
