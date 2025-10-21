# Dynamic Spawn Rate System

## Overview
The enemy spawn system now dynamically adjusts based on the wave number, creating escalating pressure as the game progresses. Combines two mechanics: **Faster Spawning** and **Burst Spawning**.

## 🚀 Mechanic 1: Progressively Faster Spawning

### How It Works
Each wave, enemies spawn faster than the previous wave.

**Formula:**
```
Spawn Interval = Base Interval × (1.0 - (Wave - 1) × Speed Increase)
Minimum: 0.5 seconds (capped)
```

### Configuration
```gdscript
@export var base_spawn_interval: float = 2.0       # Starting spawn time
@export var spawn_speedup_per_wave: float = 0.05   # 5% faster each wave
@export var min_spawn_interval: float = 0.5        # Speed cap
```

### Progression Table

| Wave | Spawn Interval | Speed Increase |
|------|----------------|----------------|
| 1 | 2.0s | Base speed |
| 2 | 1.9s | 5% faster |
| 3 | 1.8s | 10% faster |
| 5 | 1.6s | 20% faster |
| 10 | 1.0s | 50% faster |
| 15 | 0.6s | 70% faster |
| 20+ | 0.5s | 75% faster (capped) |

### Visual Impact
- **Early waves**: Steady, predictable spawns
- **Mid waves**: Noticeable pressure increase
- **Late waves**: Relentless enemy stream

---

## 💥 Mechanic 2: Burst Spawning

### How It Works
Instead of always spawning 1 enemy, there's a chance to spawn multiple enemies at once.

**Base Chance**: 20% (starts at wave 3)
**Scaling**: +10% every 5 waves

### Burst Size
- **Wave 3-9**: Spawn 2 enemies at once
- **Wave 10+**: Spawn 2-3 enemies at once (random)

### Progression Table

| Wave Range | Burst Chance | Burst Size |
|------------|--------------|------------|
| 1-2 | 0% | No bursts |
| 3-7 | 20% | 2 enemies |
| 8-12 | 30% | 2 enemies |
| 13-17 | 40% | 2-3 enemies |
| 18+ | 50% | 2-3 enemies |

### Example Wave Flow
**Wave 5:**
- Spawn 1... wait 1.6s
- Spawn 1... wait 1.6s
- Spawn **2** (burst!)... wait 1.6s
- Spawn 1... wait 1.6s
- Spawn **2** (burst!)... wait 1.6s
- etc.

---

## 🎮 Combined Effect

### Wave 1 (Tutorial)
- Spawn interval: 2.0s
- No bursts
- 10 enemies over 20 seconds
- **Difficulty**: Very Easy

### Wave 5 (Early Game)
- Spawn interval: 1.6s
- 20% burst chance (2 enemies)
- 30 enemies, some in pairs
- **Difficulty**: Moderate

### Wave 10 (Mid Game)
- Spawn interval: 1.0s
- 30% burst chance (2-3 enemies)
- 55 enemies, many in bursts
- **Difficulty**: Challenging

### Wave 20+ (Late Game)
- Spawn interval: 0.5s (cap)
- 50% burst chance (2-3 enemies)
- 105 enemies, half spawn in bursts
- **Difficulty**: Intense!

---

## 🔧 Tunable Parameters

All values can be adjusted in the Godot inspector:

### `base_spawn_interval` (default: 2.0)
- Higher = easier start
- Lower = harder from beginning

### `spawn_speedup_per_wave` (default: 0.05)
- Higher = faster difficulty ramp
- Lower = gradual increase
- 0.05 = 5% faster per wave

### `min_spawn_interval` (default: 0.5)
- Prevents spawn rate from becoming too insane
- Lower = more chaotic late game
- Higher = more manageable late game

### Burst Logic (in code)
- Modify `get_burst_size()` to change burst behavior
- Adjust burst chances and sizes per wave

---

## 📊 Mathematical Analysis

### Total Wave Duration

**Without Bursts:**
Wave duration = Enemy Count × Spawn Interval

**With Bursts (approximate):**
Effective spawn count reduces due to multiple enemies per tick

**Example Wave 10:**
- 55 enemies
- 1.0s interval
- ~30% burst rate (2-3 enemies)
- Estimated duration: 40-45 seconds (vs 55s without bursts)

### Difficulty Curve

The combination creates exponential pressure:
1. **More enemies** (+5 per wave)
2. **Faster spawns** (-5% interval per wave)
3. **Burst spawns** (+10% chance per 5 waves)

**Result**: Wave 10 is ~3x harder than Wave 1

---

## 🎯 Strategy Implications

### Early Waves (1-5)
- Focus on damage upgrades
- Learn enemy patterns
- Steady pace allows careful aiming

### Mid Waves (6-12)
- Fire rate becomes crucial
- Bursts require quick reactions
- Multi-shot helps with clusters

### Late Waves (13+)
- Constant pressure
- Need balanced upgrades
- Every second counts

---

## 🐛 Debug Output

The system prints spawn info to console:
```
Wave 1: Spawn interval = 2.00 seconds
Wave 5: Spawn interval = 1.60 seconds
Wave 10: Spawn interval = 1.00 seconds
```

Use this to verify spawn rates are working correctly.

---

## 🚀 Future Enhancements

Potential additions:

### 1. **Wave Phases**
- Start slow, accelerate in middle, calm at end
- Creates dramatic tension

### 2. **Special Spawn Events**
- Every 5 waves: Boss wave with different spawn pattern
- Challenge waves with all enemies at once

### 3. **Adaptive Difficulty**
- If player is struggling, spawn slower
- If dominating, increase pressure

### 4. **Spawn Warnings**
- Visual indicator before burst spawns
- Audio cue for incoming wave

### 5. **Configurable Presets**
- Easy Mode: 0.03 speedup, 10% burst
- Normal Mode: 0.05 speedup, 20% burst (current)
- Hard Mode: 0.07 speedup, 30% burst
- Insane Mode: 0.1 speedup, 50% burst

---

## ✅ Implementation Complete!

The dynamic spawn system is now active! You'll notice:
- Waves get progressively more intense
- Occasional "oh crap" moments when bursts spawn
- Late game feels genuinely challenging
- Clear difficulty progression

**The game now has teeth!** 🦷🎮
