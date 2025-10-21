# Soul Multiplier System

## Overview
Higher difficulties now reward more souls! This creates a risk vs reward system where harder challenges provide faster progression.

## 💰 Soul Multipliers by Difficulty

| Difficulty | Soul Multiplier | Souls per Enemy | Example (10 enemies killed) |
|------------|-----------------|-----------------|------------------------------|
| **Easy** | 1.0x | 1 soul | 10 souls |
| **Normal** | 1.0x | 1 soul | 10 souls |
| **Hard** | 2.0x | 2 souls | 20 souls |
| **Insane** | 3.0x | 3 souls | 30 souls |

## 🎮 How It Works

### When Enemy Dies:
```gdscript
func add_soul():
    var soul_value = int(ConfigManager.current_config.soul_multiplier)
    souls_this_run += soul_value  // Add 1, 2, or 3 souls
```

### Soul Collection:
- **Easy/Normal**: Each enemy = 1 soul
- **Hard**: Each enemy = 2 souls (double rewards!)
- **Insane**: Each enemy = 3 souls (triple rewards!)

## 📊 Progression Comparison

### Wave 5 Completion (30 enemies killed):

**Easy Mode:**
- Souls earned: 30
- Upgrade costs: 3-7 souls
- Can buy: ~4-10 upgrades

**Normal Mode:**
- Souls earned: 30
- Upgrade costs: 5-10 souls
- Can buy: ~3-6 upgrades

**Hard Mode:**
- Souls earned: 60 (2x multiplier!)
- Upgrade costs: 7-15 souls
- Can buy: ~4-8 upgrades

**Insane Mode:**
- Souls earned: 90 (3x multiplier!)
- Upgrade costs: 10-20 souls
- Can buy: ~4-9 upgrades

## ⚖️ Risk vs Reward Balance

### Why This System Works:

1. **Hard Mode**: 2x souls, but costs are ~1.5x higher
   - Net benefit: You progress ~33% faster
   - Challenge: Enemies are harder, faster spawns

2. **Insane Mode**: 3x souls, but costs are ~2x higher
   - Net benefit: You progress ~50% faster
   - Challenge: Extreme difficulty, many will fail

3. **Easy/Normal**: Standard progression
   - Balanced for learning/enjoyment
   - No pressure to play harder modes

## 🎯 Strategic Implications

### For Players Who:

**Want Fast Progression:**
- Play Hard/Insane for more souls
- Upgrade faster, unlock more builds
- Greater risk = greater reward

**Want to Learn:**
- Play Easy/Normal at standard pace
- Focus on mechanics, not speed
- Still fully viable path

**Want Challenge:**
- Insane mode for bragging rights
- 3x souls make it slightly more forgiving
- Still incredibly hard

## 💡 Meta-Progression Benefits

Since upgrades persist between runs (meta-progression), higher difficulties accelerate your overall progression:

**10 Runs on Normal:**
- ~300 souls total
- ~15-30 permanent upgrades

**10 Runs on Hard:**
- ~600 souls total (2x)
- ~30-40 permanent upgrades

**10 Runs on Insane:**
- ~900 souls total (3x)
- ~45-50 permanent upgrades

The harder you play, the faster you become permanently stronger!

## 🔧 Configuration

In config JSON files:
```json
"reward_settings": {
    "soul_multiplier": 2.0  // 2x souls
}
```

## 📝 UI Changes

Difficulty menu now shows:
- **Hard**: "2x Soul Rewards!"
- **Insane**: "3x Soul Rewards for the brave!"

Clear communication that higher risk = higher reward!

## 🎨 Visual Feedback Ideas (Future)

Potential enhancements:
- Different colored souls based on difficulty
- "x2!" or "x3!" popup when collecting souls
- Soul counter sparkles in Hard/Insane
- End-of-wave summary shows multiplier

## 🧮 Math Behind the Balance

### Upgrade Cost Scaling:
- Normal: Base costs (5-10 souls)
- Hard: 1.4-1.5x costs, 2x rewards
- Insane: 2x costs, 3x rewards

### Net Effect:
- Hard: ~33% faster progression
- Insane: ~50% faster progression

This ensures harder difficulties feel rewarding without being overpowered.

## ✅ Benefits

✅ **Incentivizes Challenge**: Players have reason to try harder modes
✅ **Faster Progression**: Skilled players can advance quicker
✅ **Still Balanced**: Costs scale too, not purely easier
✅ **Player Choice**: No pressure to play hard mode
✅ **Clear Communication**: UI shows the benefit

## 🐛 Testing

Test scenarios:
1. Kill 10 enemies on Easy → Should get 10 souls
2. Kill 10 enemies on Normal → Should get 10 souls
3. Kill 10 enemies on Hard → Should get 20 souls
4. Kill 10 enemies on Insane → Should get 30 souls

Console output will show:
```
Soul added! souls_this_run: 2 (Hard mode)
Soul added! souls_this_run: 3 (Insane mode)
```

---

**Risk vs Reward: Now players can choose their path to power!** 💎⚡
