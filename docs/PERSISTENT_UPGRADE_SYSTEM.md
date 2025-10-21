# Persistent Upgrade System 🔄

## Overview

A meta-progression system where players earn persistent souls from runs and invest them in permanent upgrades that carry across all games.

---

## 🎯 **System Features**

### **Persistent Souls:**
- Earned from completed waves (full amount on victory)
- Earned from deaths (half amount on death)
- Separate from run souls (during gameplay)
- Never lost, only spent on upgrades

### **Persistent Upgrades:**
- Purchased with persistent souls
- Permanent across all runs
- Reset-able with full refund
- JSON-configurable

### **7 Upgrade Types:**
1. **Fire Rate** - +5% per level (Max 10)
2. **Max Health** - +1 HP per level (Max 10)
3. **Base Damage** - +1 damage per level (Max 3)
4. **Starting Multi-Shot** - +1 projectile per level (Max 2)
5. **Projectile Size** - +1% size per level (Max 10)
6. **Projectile Speed** - +2% speed per level (Max 10)
7. **Unlock Homing** - Unlocks homing projectiles (1 level)

---

## 📁 **Files Created**

### **1. data/persistent_upgrades.json**
Configuration for all persistent upgrades:
```json
{
  "upgrades": {
    "fire_rate": {
      "name": "Fire Rate",
      "description": "Increases tower shooting speed by 5% per level",
      "max_level": 10,
      "base_cost": 10,
      "cost_increase_per_level": 5,
      "value_per_level": 0.05,
      "value_type": "multiplier"
    }
  }
}
```

### **2. autoload/persistent_upgrade_manager.gd**
Manages persistent upgrades and souls:
- Load/save persistent data
- Purchase upgrades
- Calculate costs
- Apply bonuses to game

### **3. scenes/persistent_upgrades_menu.tscn**
UI for purchasing upgrades:
- Grid layout of upgrade cards
- Shows level, cost, description
- Reset all button
- Back to menu button

### **4. scripts/persistent_upgrades_menu.gd**
Controls upgrade menu logic

---

## 💰 **Soul Flow**

### **During Gameplay:**
```
Kill Enemy → souls_this_run++
Complete Wave → persistent_souls += souls_this_run (100%)
Death → persistent_souls += souls_this_run * 0.5 (50%)
```

### **Between Runs:**
```
persistent_souls (saved)
    ↓
Spend on Upgrades
    ↓
Apply to next run
```

---

## 🎮 **User Flow**

### **1. Main Menu**
```
[Play] [Upgrades] [Options] [Exit]
        ↓
Persistent Upgrades Menu
```

### **2. Upgrades Menu**
```
┌─────────────────────────────┐
│   Persistent Upgrades       │
│   Souls: 150                │
├─────────────────────────────┤
│ ┌────────┐ ┌────────┐       │
│ │Fire    │ │Health  │ ...   │
│ │Rate    │ │+1      │       │
│ │Level:2 │ │Level:5 │       │
│ │[15💎]  │ │[28💎]  │       │
│ └────────┘ └────────┘       │
├─────────────────────────────┤
│  [Reset All] [Back to Menu] │
└─────────────────────────────┘
```

### **3. Gameplay Integration**
```
Start Game
    ↓
Apply Persistent Upgrades
    ↓
Play with bonuses
    ↓
Earn souls → persistent_souls
    ↓
Return to menu
```

---

## 📊 **Upgrade Costs**

### **Cost Formula:**
```
cost = base_cost + (current_level × cost_increase_per_level)
```

### **Example: Fire Rate**
- Base cost: 10
- Increase per level: 5

| Level | Cost | Total Spent |
|-------|------|-------------|
| 0→1   | 10   | 10          |
| 1→2   | 15   | 25          |
| 2→3   | 20   | 45          |
| 3→4   | 25   | 70          |
| ...   | ...  | ...         |
| 9→10  | 55   | 325         |

**Total to max (10 levels): 325 souls**

### **All Upgrades Max Cost:**

| Upgrade | Max Level | Total Cost |
|---------|-----------|------------|
| Fire Rate | 10 | 325 |
| Max Health | 10 | 260 |
| Base Damage | 3 | 75 |
| Multi-Shot | 2 | 65 |
| Projectile Size | 10 | 195 |
| Projectile Speed | 10 | 250 |
| Unlock Homing | 1 | 50 |

**TOTAL: 1,220 souls to max everything**

---

## 🔧 **Technical Integration**

### **Persistent Upgrade Manager API:**

```gdscript
# Purchase upgrade
PersistentUpgradeManager.purchase_upgrade("fire_rate") -> bool

# Get upgrade level
PersistentUpgradeManager.get_upgrade_level("fire_rate") -> int

# Get upgrade cost
PersistentUpgradeManager.get_upgrade_cost("fire_rate") -> int

# Check if maxed
PersistentUpgradeManager.is_upgrade_maxed("fire_rate") -> bool

# Check if unlocked
PersistentUpgradeManager.is_unlocked("unlock_homing") -> bool

# Get bonus value
PersistentUpgradeManager.get_upgrade_bonus("fire_rate") -> float

# Add souls
PersistentUpgradeManager.add_persistent_souls(amount)

# Reset all
PersistentUpgradeManager.reset_all_upgrades()

# Apply upgrades to game
PersistentUpgradeManager.apply_persistent_upgrades()
```

### **Game Manager Integration:**

```gdscript
func start_new_game():
    # Reset to base
    tower_max_health = 10
    projectile_damage = 1
    # ... etc
    
    # Apply persistent bonuses
    PersistentUpgradeManager.apply_persistent_upgrades()
    # Now tower_max_health might be 15, etc.

func complete_wave():
    # Transfer souls to persistent
    PersistentUpgradeManager.add_souls_from_run(souls_this_run, true)

func fail_wave():
    # Transfer half souls to persistent
    PersistentUpgradeManager.add_souls_from_run(souls_this_run, false)
```

### **Tower Integration:**

```gdscript
func shoot():
    var proj_data = current_projectile_data.duplicate_data()
    
    # Apply persistent bonuses
    var size_bonus = PersistentUpgradeManager.get_upgrade_bonus("projectile_size")
    proj_data.size *= (1.0 + size_bonus)
    
    var speed_bonus = PersistentUpgradeManager.get_upgrade_bonus("projectile_speed")
    proj_data.base_speed *= (1.0 + speed_bonus)
```

---

## 💾 **Save System**

### **Save File Location:**
```
user://persistent_upgrades.save
```

### **Save Data Structure:**
```json
{
  "persistent_souls": 150,
  "upgrade_levels": {
    "fire_rate": 2,
    "max_health": 5,
    "base_damage": 1,
    "starting_multishot": 0,
    "projectile_size": 3,
    "projectile_speed": 4,
    "unlock_homing": 1
  }
}
```

### **Auto-Save Events:**
- After purchasing upgrade
- After resetting upgrades
- After earning souls from run

---

## 🎨 **UI Components**

### **Upgrade Card:**
```
┌──────────────────────────┐
│  Fire Rate               │ ← Name
│  Increases tower shooting│ ← Description
│  speed by 5% per level   │
│  Level: 2 / 10           │ ← Progress
│  [Upgrade - 15 Souls]    │ ← Button
└──────────────────────────┘
```

### **States:**
- **Can Afford:** Button enabled, shows cost
- **Cannot Afford:** Button disabled (grayed), shows cost
- **Maxed:** Button disabled, shows "MAX LEVEL"

---

## 🎯 **Balancing**

### **Soul Gain Rates:**
- Easy mode: Base (1.0x multiplier)
- Normal mode: Base (1.0x multiplier)
- Hard mode: More enemies = more souls
- Insane mode: 3x soul multiplier per enemy

### **Example Run:**
```
Wave 1: 10 enemies × 1 soul = 10 souls
Wave 2: 12 enemies × 1 soul = 12 souls
Wave 3: 14 enemies × 1 soul = 14 souls
Die on Wave 3:
Total earned: 36 souls
Persistent souls gained: 36 × 0.5 = 18 souls
```

### **Progression Estimate:**
- Beginner (Waves 1-3): ~15-20 persistent souls per run
- Intermediate (Waves 1-5): ~30-40 persistent souls per run
- Advanced (Waves 1-10+): ~80-100+ persistent souls per run

**Time to max all upgrades:**
- Casual (15 souls/run): ~82 runs
- Regular (40 souls/run): ~31 runs
- Hardcore (100 souls/run): ~13 runs

---

## 🔄 **Reset System**

### **Full Refund:**
```gdscript
func reset_all_upgrades():
    # Calculate total spent
    var refund = 0
    for each upgrade:
        for each level:
            refund += cost_of_that_level
    
    # Add back to persistent souls
    persistent_souls += refund
    
    # Reset all levels to 0
    upgrade_levels = {}
```

**Example:**
- Fire Rate Level 3 (10+15+20 = 45 souls spent)
- Health Level 2 (8+12 = 20 souls spent)
- **Reset → Get 65 souls back**

---

## 🧪 **Testing Checklist**

### **Soul Flow:**
- [ ] Kill enemies → souls_this_run increases
- [ ] Complete wave → persistent_souls gains 100%
- [ ] Die → persistent_souls gains 50%
- [ ] Persistent souls saved between sessions

### **Upgrade Purchase:**
- [ ] Can purchase when have enough souls
- [ ] Cannot purchase when not enough souls
- [ ] Level increases after purchase
- [ ] Souls deducted correctly
- [ ] Cost increases each level
- [ ] Cannot upgrade past max level

### **Upgrade Application:**
- [ ] Fire rate bonus applies to shooting
- [ ] Health bonus adds to starting HP
- [ ] Damage bonus increases projectile damage
- [ ] Multi-shot adds projectiles at start
- [ ] Size bonus makes projectiles bigger
- [ ] Speed bonus makes projectiles faster
- [ ] Homing unlocks homing projectiles

### **UI:**
- [ ] Souls display updates correctly
- [ ] Upgrade buttons show correct cost
- [ ] Buttons disabled when can't afford
- [ ] Buttons show "MAX" when maxed
- [ ] Level display correct
- [ ] Reset refunds correctly

### **Persistence:**
- [ ] Upgrades saved between sessions
- [ ] Souls saved between sessions
- [ ] Upgrades apply to new runs
- [ ] Menu accessible from main menu

---

## 🚀 **Future Enhancements**

### **Possible Additions:**

1. **More Upgrades:**
   - Soul gain multiplier
   - Starting geometry unlocks
   - Wave skip token
   - Auto-aim toggle
   - Projectile pierce

2. **Prestige System:**
   - Reset all upgrades for prestige points
   - Unlock special bonuses
   - Harder difficulties with better rewards

3. **Achievements:**
   - "First Blood" - Kill 100 enemies
   - "Fully Loaded" - Max all upgrades
   - "Speedrunner" - Complete wave 10 in under 5 minutes

4. **Visual Upgrades:**
   - Tower skins
   - Projectile trails
   - Death effects

5. **QoL Features:**
   - Confirmation dialog for reset
   - Upgrade preview (show stats before purchase)
   - Undo last upgrade (with cost)
   - Sorting/filtering options

---

## ✅ **Implementation Complete!**

**New System Includes:**
- ✅ 7 persistent upgrades
- ✅ JSON configuration
- ✅ Auto-save system
- ✅ Full refund reset
- ✅ Main menu integration
- ✅ Upgrade menu UI
- ✅ Soul transfer from runs
- ✅ Bonus application to gameplay

**Files Created/Modified:** 8
- `data/persistent_upgrades.json` (NEW)
- `autoload/persistent_upgrade_manager.gd` (NEW)
- `scenes/persistent_upgrades_menu.tscn` (NEW)
- `scripts/persistent_upgrades_menu.gd` (NEW)
- `project.godot` (MODIFIED - added autoload)
- `scenes/main_menu.tscn` (MODIFIED - added button)
- `scripts/main_menu.gd` (MODIFIED - added handler)
- `autoload/game_manager.gd` (MODIFIED - soul transfer)
- `scripts/tower.gd` (MODIFIED - apply bonuses)

**Ready to play and progress!** 🎮✨
