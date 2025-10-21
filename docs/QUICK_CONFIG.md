# Quick Config Reference

## 🎮 Change Difficulty

Edit `autoload/config_manager.gd` line 6:

```gdscript
const CONFIG_FILE: String = "res://data/config/game_config.json"     # Normal
const CONFIG_FILE: String = "res://data/config/easy_mode.json"       # Easy
const CONFIG_FILE: String = "res://data/config/hard_mode.json"       # Hard
const CONFIG_FILE: String = "res://data/config/insane_mode.json"     # Insane
```

## 📝 Quick Edits

Want faster enemies? Edit `game_config.json`:
```json
"global_speed_multiplier": 1.5  // 50% faster
```

Want cheaper upgrades?
```json
"health_upgrade_cost": 3  // Was 5
```

Want more enemies?
```json
"base_enemy_count": 15  // Was 10
```

Want faster spawns?
```json
"base_spawn_interval": 1.0  // Was 2.0
```

## 🔄 Then restart the game!

**Note**: ConfigManager loads BEFORE GameManager, so order matters in project.godot autoloads!
