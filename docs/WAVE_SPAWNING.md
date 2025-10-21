# Enemy Wave Spawning System

## Overview
Enemy spawning is now **completely controlled by JSON files**! Each enemy has a `min_wave` property that determines when it can start appearing.

## How It Works

### Enemy JSON Format
```json
{
	"name": "Runner",
	"health": 1,
	"speed": 100.0,
	"min_wave": 3,  // <-- This enemy appears starting from wave 3
	...
}
```

### Current Enemy Schedule

| Enemy | Min Wave | Description |
|-------|----------|-------------|
| **Grunt** | 1 | Available from the start |
| **Runner** | 3 | Appears from wave 3 onwards |
| **Swarm** | 5 | Appears from wave 5 onwards |
| **Tank** | 8 | Appears from wave 8 onwards |

### What Happens Each Wave

The system automatically:
1. Checks current wave number
2. Gets all enemies where `min_wave <= current_wave`
3. Randomly picks from available enemies
4. **Equal probability** for all available enemies

**Wave 1-2**: Only Grunt
**Wave 3-4**: Grunt OR Runner (50/50 chance)
**Wave 5-7**: Grunt OR Runner OR Swarm (33/33/33 chance)
**Wave 8+**: Grunt OR Runner OR Swarm OR Tank (25% each)

## Creating New Enemies

Just create a JSON file and set `min_wave`:

```json
{
	"name": "Elite",
	"health": 10,
	"speed": 40.0,
	"attack_damage": 3,
	"attack_cooldown": 1.0,
	"souls_worth": 5,
	"shape": "hexagon",
	"size": 25.0,
	"color": {"r": 0.0, "g": 0.0, "b": 1.0, "a": 1.0},
	"min_wave": 15,  // Only appears on wave 15+
	"description": "Powerful late-game enemy"
}
```

**That's it!** No code changes needed.

## Adjusting Spawn Rates

Want different probabilities? You can:

### Option 1: Adjust min_wave
Make enemies appear earlier or later by changing their `min_wave` value.

### Option 2: Create Variants
Want 2x more Grunts than Runners? Create two grunt files:
- `grunt.json` (min_wave: 1)
- `grunt_variant.json` (min_wave: 1, slightly different stats)

### Option 3: Weighted Spawning (Future Enhancement)
Could add a `spawn_weight` property to control probability.

## No More Hardcoded Waves!

The old system had hardcoded arrays like:
```gdscript
// OLD - Don't do this anymore!
if current_wave <= 4:
	available_enemies = ["grunt", "grunt", "runner"]
```

The new system reads directly from JSON:
```gdscript
// NEW - Automatic!
return EnemyManager.get_random_enemy_for_wave(current_wave)
```

## Benefits

✅ **Easy to balance** - Change one number in JSON
✅ **No code changes** - Add enemies without programming
✅ **Clear progression** - See the schedule at a glance in JSON files
✅ **Moddable** - Players could add custom enemies!

## Testing

Run the game and check the console. You'll see which enemies loaded:
```
Loaded enemy type: grunt - Grunt (min_wave: 1)
Loaded enemy type: runner - Runner (min_wave: 3)
Loaded enemy type: swarm - Swarm (min_wave: 5)
Loaded enemy type: tank - Tank (min_wave: 8)
```

Play through waves and watch new enemy types appear automatically at their scheduled waves!
