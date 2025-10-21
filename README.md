# Climb To Heaven - Tower Defense Game

A 2D top-down tower defense game built with Godot 4.5.1

## Game Overview

Control a tower in the center of the screen and defend against waves of enemies. Survive waves to earn souls and upgrade your tower's capabilities.

## How to Play

### Controls
- **Mouse/Touch**: Aim the tower (automatically follows cursor/touch)
- **Left Click/Touch**: Shoot projectiles

### Game Mechanics

1. **Tower**
   - Fixed position in the center of the screen
   - Rotates to face mouse/touch position
   - Has 10 health (upgradeable)
   - Shoots projectiles on click/touch

2. **Enemies**
   - Spawn around the map edges
   - Move toward the tower
   - Have 2 health each
   - Attack tower when in range (1 damage per second)
   - Drop 1 soul when killed

3. **Projectiles**
   - Deal 1 damage (upgradeable)
   - Travel in straight line
   - Destroy on impact

4. **Waves**
   - Start with 10 enemies
   - Increases by 5 enemies each wave
   - Complete wave by killing all enemies

### Upgrades

Spend souls between waves to upgrade your tower:

- **Health Upgrade** (5 souls): +5 max health
- **Damage Upgrade** (5 souls): +1 projectile damage
- **Multi-Shot Upgrade** (10 souls): +1 projectile per shot

### Soul Rewards

- **Wave Complete**: Gain all souls collected during the wave
- **Tower Destroyed**: Gain half the souls collected during the wave

## Project Structure

```
ClimbToHeaven/
├── autoload/
│   └── game_manager.gd      # Global game state and upgrades
├── scenes/
│   ├── main.tscn            # Main game scene
│   ├── tower.tscn           # Player tower
│   ├── enemy.tscn           # Enemy entity
│   ├── projectile.tscn      # Tower projectile
│   └── ui.tscn              # User interface
└── scripts/
    ├── level_manager.gd     # Wave management and spawning
    ├── tower.gd             # Tower behavior
    ├── enemy.gd             # Enemy AI
    ├── projectile.gd        # Projectile physics
    └── ui.gd                # UI management
```

## Technical Details

- **Engine**: Godot 4.5.1
- **Rendering**: Mobile compatibility renderer
- **Resolution**: 1152x648 (windowed fullscreen)
- **Physics Layers**:
  - Layer 1: Tower
  - Layer 2: Enemy
  - Layer 3: Projectile

## Features Implemented

✅ Tower shooting mechanics

✅ Enemy spawning and AI

✅ Wave system

✅ Soul collection

✅ Upgrade system (Health, Damage, Multi-shot)

✅ UI (HUD, upgrade menu, results screen)

✅ Collision detection

✅ Visual feedback (damage flash)

## Future Enhancements

- Different enemy types
- Special abilities for tower
- Power-ups and pickups
- More upgrade options
- Background music and sound effects
- Better visual assets
- Particle effects
- Save/load system
- Difficulty settings

## Getting Started

1. Open the project in Godot 4.5.1 or later
2. Run the project (F5)
3. Click "Start Wave" to begin
4. Click/touch to shoot enemies
5. Upgrade between waves
6. Survive as long as possible!

## Credits

Created for the Climb To Heaven project
Built with Godot Engine
