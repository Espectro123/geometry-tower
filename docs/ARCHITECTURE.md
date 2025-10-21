# Climb To Heaven - Complete Architecture Documentation 🏗️

**Version:** 1.0  
**Last Updated:** October 2025  
**Engine:** Godot 4.5.1  
**Project:** ClimbToHeaven

---

## 📋 **Table of Contents**

1. [Project Overview](#project-overview)
2. [Architecture Principles](#architecture-principles)
3. [Directory Structure](#directory-structure)
4. [System Architecture](#system-architecture)
5. [Data Management](#data-management)
6. [File Reference Guide](#file-reference-guide)
7. [Game Flow](#game-flow)
8. [Design Patterns](#design-patterns)
9. [Configuration System](#configuration-system)
10. [Save System](#save-system)
11. [Performance Considerations](#performance-considerations)
12. [Future Scalability](#future-scalability)

---

## 🎮 **Project Overview**

### **Game Concept**
A 2D top-down tower defense game where players control a central tower defending against waves of increasingly difficult enemies. Features meta-progression through persistent upgrades purchased with souls earned during gameplay.

### **Core Pillars**
1. **Accessibility** - Easy to learn, hard to master
2. **Progression** - Both in-run upgrades and persistent meta-progression
3. **Variety** - Multiple enemy types, projectile trajectories, and geometry bonuses
4. **Configurability** - JSON-driven balance for rapid iteration

### **Technical Goals**
- Mobile-first design with touch support
- Highly configurable gameplay via JSON
- Clean separation of concerns
- Data-driven enemy and upgrade systems
- Performant for long survival runs

---

## 🏗️ **Architecture Principles**

### **1. Separation of Concerns**
Each system has a clear, single responsibility:
- **Managers** handle state and orchestration (Autoloads)
- **Entities** handle their own behavior (Scenes/Scripts)
- **Data** defines configuration (JSON files)
- **UI** handles presentation and input

### **2. Data-Driven Design**
Game balance is controlled through JSON configuration files:
- No hardcoded values in gameplay code
- Easy iteration without code changes
- Designer-friendly tuning
- Version control friendly

### **3. Signal-Based Communication**
Components communicate via Godot's signal system:
- Loose coupling between systems
- Event-driven architecture
- Easy to extend without modifying existing code
- Clear data flow

### **4. Manager Pattern (Autoloads)**
Global singleton managers handle cross-cutting concerns:
- Centralized state management
- Easy access from any scene
- Lifetime management
- Consistent APIs

### **5. Resource Pattern**
Custom Resource classes for data structures:
- Type safety
- Godot editor integration
- Serialization support
- Reusability

---

## 📁 **Directory Structure**

### **Complete Project Layout**

```
climb-to-heaven/
│
├── .godot/                      # Godot engine files (generated)
│   ├── editor/                  # Editor cache and settings
│   ├── imported/                # Imported assets
│   └── shader_cache/            # Compiled shaders
│
├── autoload/                    # Singleton managers (Autoloads)
│   ├── config_manager.gd        # Difficulty configuration manager
│   ├── constants_manager.gd     # Game constants loader
│   ├── enemy_manager.gd         # Enemy type management
│   ├── game_manager.gd          # Core game state and upgrades
│   ├── geometry_manager.gd      # Geometry bonus system
│   └── persistent_upgrade_manager.gd  # Meta-progression system
│
├── data/                        # JSON configuration files
│   ├── config/                  # Difficulty configurations
│   │   ├── game_config.json     # Default/Normal mode
│   │   ├── easy_mode.json       # Easy difficulty
│   │   ├── hard_mode.json       # Hard difficulty
│   │   └── insane_mode.json     # Insane difficulty
│   ├── enemies/                 # Enemy type definitions
│   │   ├── grunt.json           # Basic enemy
│   │   ├── runner.json          # Fast enemy
│   │   ├── swarm.json           # Small enemy
│   │   └── tank.json            # Tanky enemy
│   ├── game_constants.json      # All game constants (52 values)
│   └── persistent_upgrades.json # Persistent upgrade definitions
│
├── docs/                        # Documentation (22 files)
│   ├── INDEX.md                 # Documentation index
│   ├── README.md                # Project overview
│   ├── ARCHITECTURE.md          # This file
│   ├── *_SYSTEM.md              # System documentation
│   ├── *_FIX.md                 # Bug fix documentation
│   └── CODE_REVIEW.md           # Code quality review
│
├── scenes/                      # Godot scene files (.tscn)
│   ├── main.tscn                # Main gameplay scene (Level)
│   ├── main_menu.tscn           # Main menu
│   ├── difficulty_menu.tscn     # Difficulty selection
│   ├── options_menu.tscn        # Options screen
│   ├── persistent_upgrades_menu.tscn  # Meta-progression menu
│   ├── geometry_selection.tscn  # Geometry choice UI
│   ├── tower.tscn               # Player tower entity
│   ├── enemy.tscn               # Enemy entity template
│   ├── projectile.tscn          # Projectile entity
│   └── ui.tscn                  # In-game HUD
│
├── scripts/                     # GDScript files
│   ├── difficulty_menu.gd       # Difficulty menu controller
│   ├── main_menu.gd             # Main menu controller
│   ├── options_menu.gd          # Options menu controller
│   ├── persistent_upgrades_menu.gd  # Persistent upgrades UI
│   ├── geometry_selection.gd    # Geometry selection UI
│   ├── level_manager.gd         # Wave spawning and management
│   ├── tower.gd                 # Tower behavior and shooting
│   ├── enemy.gd                 # Enemy AI and behavior
│   ├── projectile.gd            # Projectile movement and collision
│   ├── ui.gd                    # In-game HUD controller
│   ├── enemy_data.gd            # Enemy data Resource class
│   ├── geometry_data.gd         # Geometry data Resource class
│   ├── projectile_data.gd       # Projectile data Resource class
│   └── game_config.gd           # Config data Resource class
│
├── icon.svg                     # Project icon
└── project.godot                # Godot project configuration

```

### **Directory Purposes**

| Directory | Purpose | Owner |
|-----------|---------|-------|
| **autoload/** | Singleton managers, global state | Developers |
| **data/** | JSON configurations, balance tuning | Designers |
| **docs/** | Technical documentation | Team |
| **scenes/** | Godot scenes, entity templates | Developers |
| **scripts/** | GDScript logic and controllers | Developers |

---

## 🧩 **System Architecture**

### **High-Level System Diagram**

```
┌─────────────────────────────────────────────────┐
│              AUTOLOAD MANAGERS                  │
│  (Global Singletons - Always Available)         │
├─────────────────────────────────────────────────┤
│  ConfigManager     │  Game difficulty config    │
│  ConstantsManager  │  Load game constants       │
│  EnemyManager      │  Enemy type management     │
│  GameManager       │  Run state, souls, upgrades│
│  GeometryManager   │  Geometry bonuses          │
│  PersistentUpgradeManager │  Meta-progression   │
└─────────────────────────────────────────────────┘
                        ▲
                        │ Access via singleton reference
                        │
┌───────────────────────┴─────────────────────────┐
│                    SCENES                       │
│  (Gameplay Entities and UI)                     │
├─────────────────────────────────────────────────┤
│  Main Menu    │  Entry point                    │
│  Difficulty   │  Config selection               │
│  Main (Level) │  Core gameplay loop             │
│    ├─ Tower   │  Player entity                  │
│    ├─ Enemies │  Spawned dynamically            │
│    ├─ Projectiles │  Created on shoot           │
│    └─ UI      │  HUD, menus, results            │
│  Persistent Upgrades │  Meta-progression shop   │
└─────────────────────────────────────────────────┘
                        ▲
                        │ Load configuration
                        │
┌───────────────────────┴─────────────────────────┐
│                  DATA FILES                     │
│  (JSON Configuration)                           │
├─────────────────────────────────────────────────┤
│  game_constants.json │  52 tunable constants    │
│  persistent_upgrades.json │  7 upgrade defs     │
│  config/*.json       │  4 difficulty presets    │
│  enemies/*.json      │  4 enemy type definitions│
└─────────────────────────────────────────────────┘
```

### **Data Flow Diagram**

```
Player Action (Click/Touch)
        ↓
    Tower.gd
        ↓
    Spawn Projectile
        ↓
    Projectile.gd → Enemy.gd (Collision)
        ↓
    Enemy Dies
        ↓
    GameManager.add_soul()
        ↓
    souls_changed signal
        ↓
    UI.gd updates display
        ↓
    Wave Complete
        ↓
    LevelManager.wave_completed()
        ↓
    Show Upgrade Menu / Geometry Selection
        ↓
    Player Upgrades
        ↓
    GameManager state updated
        ↓
    Next Wave Starts
```

### **Signal Flow**

```
GameManager.souls_changed
    → UI.update_souls()
    → UI.update_upgrade_buttons()

Tower.health_changed
    → LevelManager._on_tower_health_changed()
    → UI.update_health()

Tower.tower_destroyed
    → LevelManager._on_tower_destroyed()
    → GameManager.fail_wave()
    → UI.show_game_over()

Enemy.enemy_died
    → LevelManager._on_enemy_died()
    → LevelManager.check_wave_completion()

PersistentUpgradeManager.persistent_souls_changed
    → PersistentUpgradesMenu._on_souls_changed()
    → Update UI displays
```

---

## 💾 **Data Management**

### **Data Storage Strategy**

#### **1. Configuration Data (JSON)**
- **Location:** `/data/` directory
- **Format:** JSON files
- **Loaded:** At game start or scene change
- **Cached:** In manager autoloads
- **Modified:** Only by designers, not at runtime

#### **2. Run State (In-Memory)**
- **Location:** `GameManager` singleton
- **Scope:** Current gameplay session
- **Lifetime:** Lost on death/victory
- **Examples:** souls_this_run, tower stats

#### **3. Persistent Data (Save File)**
- **Location:** `user://persistent_upgrades.save`
- **Format:** JSON
- **Managed By:** `PersistentUpgradeManager`
- **Lifetime:** Permanent across sessions
- **Examples:** Persistent souls, upgrade levels

#### **4. Constants (Loaded JSON)**
- **Location:** `/data/game_constants.json`
- **Format:** JSON with descriptions
- **Loaded By:** `ConstantsManager`
- **Cached:** In memory for fast access
- **Purpose:** Eliminate magic numbers

### **Data Loading Order**

```
1. Engine Start
   ↓
2. Autoload Managers Initialize
   ├─ ConstantsManager loads game_constants.json
   ├─ EnemyManager loads enemies/*.json
   ├─ PersistentUpgradeManager loads save file
   └─ ConfigManager ready (no load yet)
   ↓
3. Main Menu Loads
   ↓
4. Difficulty Selected
   ↓
5. ConfigManager loads selected config/*.json
   ↓
6. GameManager.start_new_game()
   ├─ Reset run state
   └─ Apply persistent upgrades
   ↓
7. Main Scene Loads
   ↓
8. Gameplay Begins
```

---

## 📖 **File Reference Guide**

### **Autoload Managers**

#### **constants_manager.gd**
**Purpose:** Load and provide access to game constants from JSON  
**Responsibilities:**
- Load `game_constants.json` at startup
- Provide `get_constant(category, key, default)` API
- Cache constants in memory
- Validate JSON structure

**Key Functions:**
- `get_constant()` - Retrieve constant value
- `load_constants()` - Parse JSON file
- `_ready()` - Initialize on autoload

**Dependencies:** None  
**Used By:** All gameplay scripts

---

#### **config_manager.gd**
**Purpose:** Manage difficulty configurations  
**Responsibilities:**
- Load difficulty presets from `/data/config/`
- Switch active configuration
- Provide current config to other systems
- Validate config structure

**Key Properties:**
- `current_config: GameConfig` - Active difficulty
- `available_configs: Dictionary` - All loaded presets

**Key Functions:**
- `load_config(path)` - Load specific difficulty
- `get_config_list()` - List available difficulties

**Dependencies:** game_config.gd (Resource)  
**Used By:** DifficultyMenu, LevelManager

---

#### **enemy_manager.gd**
**Purpose:** Manage enemy type definitions  
**Responsibilities:**
- Load enemy JSONs from `/data/enemies/`
- Provide enemy data for spawning
- Handle wave-based enemy selection
- Support enemy filtering by wave

**Key Properties:**
- `enemy_database: Dictionary` - All enemy types
- Wave tier lists for progressive difficulty

**Key Functions:**
- `get_enemy_data(id)` - Get enemy definition
- `get_random_enemy_for_wave(wave)` - Wave-appropriate enemy
- `load_enemy_files()` - Parse enemy JSONs

**Dependencies:** enemy_data.gd (Resource)  
**Used By:** LevelManager

---

#### **game_manager.gd**
**Purpose:** Core game state management  
**Responsibilities:**
- Track souls (run + total)
- Manage in-run tower upgrades
- Handle wave completion/failure
- Transfer souls to persistent system
- Maintain upgrade costs and caps

**Key Properties:**
- `souls_this_run: int` - Current run souls
- `total_souls: int` - Total earned souls (in-run only)
- `tower_max_health: int` - Upgraded health
- `projectile_damage: int` - Upgraded damage
- `projectiles_per_shot: int` - Multishot count
- `tower_fire_rate: float` - Fire rate multiplier

**Key Signals:**
- `souls_changed(new_souls)` - Soul count updated
- `wave_completed(souls_earned)` - Wave finished
- `game_over()` - Tower destroyed

**Key Functions:**
- `add_soul()` - Enemy killed
- `complete_wave()` - Wave victory
- `fail_wave()` - Tower death
- `upgrade_*()` - Purchase upgrades
- `start_new_game()` - Reset for new run

**Dependencies:** ConfigManager, ConstantsManager, PersistentUpgradeManager  
**Used By:** LevelManager, UI, Tower, Enemy

---

#### **geometry_manager.gd**
**Purpose:** Geometry bonus system  
**Responsibilities:**
- Track active geometries (player choices)
- Generate random geometry options
- Calculate cumulative bonuses for enemies
- Handle geometry selection frequency

**Key Properties:**
- `active_geometries: Array[GeometryData]` - Selected bonuses
- Geometry reward schedule

**Key Functions:**
- `add_geometry(data)` - Player chooses geometry
- `get_geometry_bonuses(enemy_id)` - Calculate bonuses
- `generate_geometry_choices()` - Random options
- `should_show_geometry_selection(wave)` - Timing
- `reset_geometries()` - Clear for new run

**Dependencies:** geometry_data.gd (Resource)  
**Used By:** LevelManager, GeometrySelection, Enemy spawning

---

#### **persistent_upgrade_manager.gd**
**Purpose:** Meta-progression system  
**Responsibilities:**
- Load persistent upgrade definitions
- Manage persistent soul currency
- Handle upgrade purchases
- Save/load persistent data
- Apply upgrades to new runs

**Key Properties:**
- `persistent_souls: int` - Meta currency
- `upgrade_levels: Dictionary` - All upgrade levels
- `upgrade_config: Dictionary` - Loaded from JSON

**Key Signals:**
- `persistent_souls_changed(new_souls)` - Currency updated
- `upgrade_purchased(id, level)` - Upgrade bought

**Key Functions:**
- `purchase_upgrade(id)` - Buy upgrade level
- `get_upgrade_level(id)` - Current level
- `get_upgrade_cost(id)` - Next level cost
- `is_upgrade_maxed(id)` - At max level
- `reset_all_upgrades()` - Refund all
- `apply_persistent_upgrades()` - Start run bonuses
- `add_souls_from_run(amount, victory)` - Transfer currency

**Dependencies:** ConstantsManager  
**Used By:** GameManager, PersistentUpgradesMenu, Tower

---

### **Scene Scripts**

#### **level_manager.gd**
**Purpose:** Main gameplay orchestration  
**Scene:** main.tscn (root script)  
**Responsibilities:**
- Wave progression
- Enemy spawning (timing, position, burst)
- Wave completion detection
- Game over handling
- Coordinate tower, enemies, UI
- Show upgrade/geometry menus

**Key Properties:**
- `current_wave: int` - Wave number
- `enemies_spawned: int` - This wave
- `enemies_alive: int` - Counter (deprecated for scene tree check)
- `wave_active: bool` - Currently spawning/fighting
- `game_over: bool` - Tower destroyed

**Key Functions:**
- `_on_start_wave()` - Begin wave
- `spawn_enemy()` - Create enemy instance
- `check_wave_completion()` - Verify all dead
- `wave_completed()` - Trigger rewards
- `_on_tower_destroyed()` - Handle death
- `freeze_all_enemies()` - Stop enemy processing

**Signals Handled:**
- Tower.tower_destroyed
- Tower.health_changed
- Enemy.enemy_died
- UI.start_wave_requested
- UI upgrade signals
- UI.geometry_continue_requested

**Dependencies:** ConfigManager, GameManager, EnemyManager, GeometryManager  
**Children:** Tower, UI, SpawnTimer

---

#### **tower.gd**
**Purpose:** Player entity behavior  
**Scene:** tower.tscn  
**Responsibilities:**
- Aim at mouse/touch
- Shoot projectiles on input
- Apply fire rate and multishot
- Take damage from enemies
- Emit health changes
- Handle death state
- Apply persistent projectile bonuses

**Key Properties:**
- `current_health: int` - Current HP
- `max_health: int` - Maximum HP
- `can_shoot: bool` - Cooldown state
- `current_projectile_data: ProjectileData` - Projectile type

**Key Signals:**
- `health_changed(current, max)` - HP updated
- `tower_destroyed()` - Death

**Key Functions:**
- `shoot()` - Fire projectiles
- `take_damage(amount)` - Receive hit
- `die()` - Death sequence
- `reset_tower()` - Restore for new wave
- `update_fire_rate()` - Apply fire rate upgrade
- `set_projectile_type_*()` - Change projectile
- `apply_persistent_projectile_bonuses()` - Meta upgrades

**Input Handling:**
- Mouse click (Left button)
- Screen touch
- Keyboard (1-6 for projectile testing)

**Dependencies:** GameManager, PersistentUpgradeManager, ConstantsManager  
**Children:** Sprite2D, ShootTimer

---

#### **enemy.gd**
**Purpose:** Enemy entity AI  
**Scene:** enemy.tscn  
**Responsibilities:**
- Move toward tower
- Attack tower when in range
- Take damage from projectiles
- Award souls on death
- Visual feedback (damage flash)
- Support multiple shapes

**Key Properties:**
- `enemy_data: EnemyData` - Stats and appearance
- `current_health: int` - HP
- `tower: Node2D` - Target reference
- `can_attack: bool` - Attack cooldown
- `is_attacking: bool` - In attack range

**Key Signals:**
- `enemy_died()` - Death event

**Key Functions:**
- `initialize_with_data(data)` - Set enemy type
- `take_damage(amount)` - Receive hit
- `die()` - Death sequence
- `attack_tower()` - Deal damage
- `setup_visuals()` - Create shape
- `create_*_polygon()` - Shape generators

**Movement:**
- CharacterBody2D physics
- Direct movement toward tower
- Rotation faces tower

**Dependencies:** GameManager, ConstantsManager  
**Children:** VisualNode, CollisionShape2D, AttackTimer, DetectionArea

---

#### **projectile.gd**
**Purpose:** Projectile behavior and physics  
**Scene:** projectile.tscn  
**Responsibilities:**
- Move in trajectory pattern
- Detect collisions with enemies
- Apply damage on hit
- Self-destruct after lifetime
- Support 7 trajectory types
- Support 4 speed behaviors

**Key Properties:**
- `projectile_data: ProjectileData` - Configuration
- `damage: int` - Damage value
- `direction: Vector2` - Movement direction
- `current_speed: float` - Current velocity
- `time_alive: float` - Age tracker
- `distance_traveled: float` - Distance tracker

**Trajectory Types:**
- LINEAR - Straight line
- SINE_WAVE - Sine wave pattern
- COSINE_WAVE - Cosine wave pattern
- SPIRAL - Spiral outward
- HOMING - Track nearest enemy
- PARABOLA - Arc trajectory
- ZIGZAG - Zigzag pattern

**Speed Types:**
- CONSTANT - Fixed speed
- ACCELERATING - Speed up
- DECELERATING - Slow down
- PULSING - Oscillate speed

**Key Functions:**
- `initialize_with_data(data)` - Setup
- `calculate_trajectory_movement(delta)` - Movement
- `update_speed(delta)` - Speed modification
- `find_nearest_enemy()` - Homing support
- `_on_body_entered()` - Collision

**Dependencies:** ConstantsManager, PersistentUpgradeManager (indirectly)  
**Children:** Sprite2D, LifetimeTimer

---

#### **ui.gd**
**Purpose:** In-game HUD and menus  
**Scene:** ui.tscn  
**Responsibilities:**
- Display health, souls, wave
- Show/hide upgrade menu
- Wave complete screen
- Game over screen
- Geometry selection prompt
- Handle upgrade button clicks
- Communicate player actions via signals

**Key Signals:**
- `start_wave_requested()` - Start wave button
- `upgrade_health_requested()` - Health upgrade
- `upgrade_damage_requested()` - Damage upgrade
- `upgrade_fire_rate_requested()` - Fire rate upgrade
- `upgrade_multi_shot_requested()` - Multishot upgrade
- `geometry_continue_requested()` - Proceed to geometry

**Key Functions:**
- `update_health(current, max)` - HP display
- `update_souls(amount)` - Soul display
- `update_wave(number)` - Wave display
- `show_upgrade_menu()` - Show upgrade UI
- `hide_upgrade_menu()` - Hide upgrade UI
- `show_wave_complete(souls, has_geometry)` - Victory screen
- `show_game_over(half_souls)` - Death screen
- `update_upgrade_costs()` - Button costs
- `update_upgrade_buttons()` - Enable/disable

**UI Sections:**
- HUD - Always visible (health, souls, wave)
- UpgradeMenu - Between waves
- WaveCompletePanel - Wave victory
- GameOverPanel - Tower death

**Dependencies:** None (receives updates via signals)

---

#### **geometry_selection.gd**
**Purpose:** Geometry choice UI  
**Scene:** geometry_selection.tscn  
**Responsibilities:**
- Display 3 random geometry options
- Present bonuses clearly
- Handle player selection
- Emit selection signal

**Key Properties:**
- `choices: Array[GeometryData]` - Options

**Key Signals:**
- `geometry_selected(GeometryData)` - Player chose

**Key Functions:**
- `setup_choices(choices)` - Display options
- `_on_choice_selected(index)` - Button click

**Dependencies:** None (receives data from LevelManager)

---

#### **difficulty_menu.gd**
**Purpose:** Difficulty selection screen  
**Scene:** difficulty_menu.tscn  
**Responsibilities:**
- List available difficulties
- Load selected config
- Navigate to gameplay

**Key Functions:**
- `_on_difficulty_selected(path)` - Load config
- Loads config via ConfigManager
- Transitions to main.tscn

**Dependencies:** ConfigManager

---

#### **main_menu.gd**
**Purpose:** Main menu controller  
**Scene:** main_menu.tscn  
**Responsibilities:**
- Navigate to game modes
- Navigate to options
- Navigate to persistent upgrades
- Exit game

**Key Functions:**
- `_on_play_pressed()` - Go to difficulty menu
- `_on_upgrades_pressed()` - Go to persistent upgrades
- `_on_options_pressed()` - Go to options
- `_on_exit_pressed()` - Quit game

**Dependencies:** None

---

#### **persistent_upgrades_menu.gd**
**Purpose:** Meta-progression shop UI  
**Scene:** persistent_upgrades_menu.tscn  
**Responsibilities:**
- Display all 7 persistent upgrades
- Show costs, levels, descriptions
- Handle purchases
- Handle reset
- Update on soul changes

**Key Functions:**
- `build_upgrade_list()` - Create upgrade cards
- `create_upgrade_button(id)` - Single card
- `_on_upgrade_button_pressed(id)` - Purchase
- `_on_reset_pressed()` - Reset all
- `update_souls_display()` - Currency display

**Dependencies:** PersistentUpgradeManager

---

### **Resource Classes**

#### **enemy_data.gd**
**Type:** Resource (extends Resource)  
**Purpose:** Enemy type definition structure

**Properties:**
- `enemy_id: String` - Unique identifier
- `name: String` - Display name
- `health: int` - HP
- `speed: float` - Movement speed
- `attack_damage: int` - Tower damage
- `attack_cooldown: float` - Attack frequency
- `souls_worth: int` - Soul reward
- `size: float` - Visual size
- `shape: String` - circle/square/triangle/hexagon
- `color: Color` - Visual color
- `first_appears_wave: int` - Earliest wave
- `death_sound: String` - Audio file

---

#### **geometry_data.gd**
**Type:** Resource  
**Purpose:** Geometry bonus definition

**Properties:**
- `id: String` - Unique identifier
- `display_name: String` - UI name
- `description: String` - Effect description
- `enemy_type: String` - Target enemy or "all"
- `health_bonus: int` - HP bonus
- `speed_bonus: float` - Speed bonus
- `damage_bonus: int` - Damage bonus
- `rarity: String` - common/uncommon/rare

---

#### **projectile_data.gd**
**Type:** Resource  
**Purpose:** Projectile configuration

**Enums:**
- `TrajectoryType` - 7 trajectory patterns
- `SpeedType` - 4 speed behaviors

**Properties:**
- `damage: int` - Damage value
- `base_speed: float` - Starting speed
- `lifetime: float` - Max duration
- `trajectory_type: TrajectoryType` - Movement pattern
- `speed_type: SpeedType` - Speed behavior
- Trajectory parameters (wave amplitude, homing strength, etc.)
- `color: Color` - Visual color
- `size: float` - Visual size

**Factory Methods:**
- `create_basic()` - Linear projectile
- `create_sine_wave()` - Sine wave
- `create_homing()` - Homing projectile
- `create_accelerating()` - Accelerating projectile

---

#### **game_config.gd**
**Type:** Resource  
**Purpose:** Difficulty configuration

**Properties:**
- `config_name: String` - Difficulty name
- `starting_health: int` - Tower HP
- `base_enemy_count: int` - Wave 1 enemies
- `enemy_count_increase_per_wave: int` - Enemy scaling
- `base_spawn_interval: float` - Spawn timing
- `spawn_speedup_per_wave: float` - Speed increase
- `min_spawn_interval: float` - Fastest spawn
- `global_speed_multiplier: float` - Enemy speed multiplier
- `speed_increase_per_wave: float` - Per-wave speed bonus
- `soul_multiplier: float` - Soul reward multiplier

---

## **Game Flow**

### **Complete Game Loop**

```
1. LAUNCH
   ├─ Engine initializes
   ├─ Autoload managers load
   ├─ Main menu appears
   └─ Player sees: [Play] [Upgrades] [Options] [Exit]

2. MAIN MENU OPTIONS
   ├─ [Play] → Difficulty Menu
   ├─ [Upgrades] → Persistent Upgrades Menu
   ├─ [Options] → Options Menu
   └─ [Exit] → Quit game

3. PERSISTENT UPGRADES (Optional)
   ├─ View 7 permanent upgrades
   ├─ Purchase with persistent souls
   ├─ Reset all for full refund
   └─ Return to main menu

4. DIFFICULTY SELECTION
   ├─ Choose: Easy / Normal / Hard / Insane
   ├─ ConfigManager loads selected JSON
   └─ Navigate to gameplay

5. GAMEPLAY START
   ├─ GameManager.start_new_game()
   │  ├─ Reset run state (souls_this_run = 0)
   │  ├─ Reset temporary upgrades
   │  └─ Apply persistent upgrades
   ├─ LevelManager spawns tower
   ├─ Wave 1 auto-starts
   └─ UI shows HUD

6. WAVE ACTIVE
   ├─ Enemies spawn at intervals
   ├─ Player shoots projectiles
   ├─ Projectiles hit enemies
   ├─ Enemies die → award souls
   ├─ Enemies reach tower → attack
   └─ All enemies dead → Wave complete

7. WAVE COMPLETE
   ├─ Transfer souls_this_run to total_souls (100%)
   ├─ Transfer souls to persistent (100%)
   ├─ Show wave complete screen
   ├─ Check for geometry selection (every 3 waves)
   │  ├─ If yes: Show 3 geometry options
   │  └─ Player selects bonus
   └─ Show upgrade menu

8. UPGRADE MENU
   ├─ Display: Health / Damage / Fire Rate / Multishot
   ├─ Player purchases upgrades with souls
   ├─ Costs increase, caps apply
   ├─ Click "Start Wave" when ready
   └─ Return to step 6 (next wave)

9. GAME OVER (Tower destroyed)
   ├─ Freeze all enemies
   ├─ Transfer half souls to total (50%)
   ├─ Transfer half souls to persistent (50%)
   ├─ Show game over screen
   ├─ Display: Final wave, souls earned
   ├─ Options: [Retry] [Main Menu]
   └─ Return to step 4 or 1

10. POST-RUN
    ├─ Persistent souls saved
    ├─ Persistent upgrades persist
    ├─ Run upgrades lost
    └─ Ready for next run
```

### **Input Flow**

```
Player Input (Mouse/Touch)
    ↓
Input Event System
    ↓
┌───────────────┬──────────────┬─────────────┐
│ In-Game       │ Menus        │ UI Buttons  │
├───────────────┼──────────────┼─────────────┤
│ Click → Shoot │ Click Button │ Click Card  │
│ Move → Aim    │ Touch Select │ Touch Buy   │
└───────────────┴──────────────┴─────────────┘
    ↓
Game Logic
    ↓
Visual/Audio Feedback
```

---

## **Design Patterns**

### **1. Singleton Pattern (Autoloads)**
**Used For:** Global manager access  
**Implementation:** Godot Autoload system  
**Example:** GameManager, ConfigManager

**Benefits:**
- Single source of truth
- Global access without coupling
- Lifetime managed by engine

**Considerations:**
- Can become "god objects" if not careful
- Keep responsibilities focused
- Use signals for communication

---

### **2. Observer Pattern (Signals)**
**Used For:** Event communication  
**Implementation:** Godot signal system  
**Example:** health_changed, enemy_died

**Benefits:**
- Loose coupling
- Easy to add listeners
- Clear event flow

**Considerations:**
- Too many signals can be hard to trace
- Document signal parameters
- Disconnect when appropriate

---

### **3. Factory Pattern**
**Used For:** Enemy/projectile creation  
**Implementation:** Manager classes + Resource types  
**Example:** EnemyManager.get_enemy_data()

**Benefits:**
- Centralized creation logic
- Easy to extend with new types
- Consistent initialization

---

### **4. Strategy Pattern**
**Used For:** Projectile trajectories  
**Implementation:** Enum + match statement  
**Example:** ProjectileData.TrajectoryType

**Benefits:**
- Easy to add new trajectories
- Configurable per projectile
- No inheritance hierarchy needed

---

### **5. Resource Pattern**
**Used For:** Data structures  
**Implementation:** Custom Resource classes  
**Example:** EnemyData, GeometryData

**Benefits:**
- Type safety
- Godot editor support
- Serializable

---

### **6. Command Pattern**
**Used For:** Upgrade purchases  
**Implementation:** Upgrade functions in GameManager  
**Example:** upgrade_health(), upgrade_damage()

**Benefits:**
- Reversible (for reset)
- Loggable
- Testable

---

## **Configuration System**

### **Configuration Hierarchy**

```
game_constants.json (52 constants)
    ↓ Loaded by ConstantsManager
    ↓ Used by all systems
    ↓
┌─────────────────────┴──────────────────────┐
│                                             │
config/*.json              persistent_upgrades.json
(Difficulty configs)       (Meta-progression)
    ↓                           ↓
ConfigManager              PersistentUpgradeManager
    ↓                           ↓
LevelManager               Apply to GameManager
spawning logic             at run start
```

### **Configuration Files**

#### **game_constants.json**
**Purpose:** All tunable game values  
**Categories:**
- tower (2 constants)
- enemy (1 constant)
- level (1 constant)
- projectile (4 constants)
- projectile_trajectory (13 constants)
- projectile_colors (10 colors)
- upgrades (12 constants)
- ui (1 constant)
- visual (1 constant)

**Total:** 52 documented constants

---

#### **config/*.json**
**Purpose:** Difficulty presets  
**Files:**
- game_config.json (Normal)
- easy_mode.json
- hard_mode.json
- insane_mode.json

**Properties:**
- Starting tower health
- Enemy counts and scaling
- Spawn timing
- Speed multipliers
- Soul multipliers

**Usage:** Selected in difficulty menu, loaded by ConfigManager

---

#### **enemies/*.json**
**Purpose:** Enemy type definitions  
**Files:**
- grunt.json (Basic balanced enemy)
- runner.json (Fast, low HP)
- swarm.json (Small, weak, many)
- tank.json (Slow, high HP)

**Properties:** See enemy_data.gd

**Usage:** Loaded by EnemyManager, spawned by LevelManager

---

#### **persistent_upgrades.json**
**Purpose:** Meta-progression definitions  
**Upgrades:**
- fire_rate (10 levels)
- max_health (10 levels)
- base_damage (3 levels)
- starting_multishot (2 levels)
- projectile_size (10 levels)
- projectile_speed (10 levels)
- unlock_homing (1 level)

**Properties:**
- name, description
- max_level
- base_cost, cost_increase_per_level
- value_per_level, value_type

**Usage:** Loaded by PersistentUpgradeManager, displayed in persistent upgrades menu

---

### **Adding New Configuration**

#### **To Add a New Constant:**
1. Add to `game_constants.json` with description
2. Load in relevant script via `ConstantsManager.get_constant()`
3. Replace hardcoded value with constant reference
4. Document in constants JSON

#### **To Add a New Enemy:**
1. Create JSON in `/data/enemies/`
2. Follow enemy_data.gd structure
3. Set unique enemy_id
4. Define stats, visuals, wave appearance
5. EnemyManager auto-loads it
6. Add to wave pools in EnemyManager if needed

#### **To Add a New Difficulty:**
1. Copy existing config JSON
2. Modify values (health, spawn rate, multipliers)
3. Save in `/data/config/`
4. Add button in difficulty_menu.tscn
5. Connect button to load new config

#### **To Add a New Persistent Upgrade:**
1. Add to `persistent_upgrades.json`
2. Define costs, levels, bonuses
3. Implement in PersistentUpgradeManager.apply_persistent_upgrades()
4. Apply bonus in relevant system (Tower, GameManager, Projectile)
5. UI auto-generates from JSON

---

## **Save System**

### **Save File Location**
```
Windows: C:/Users/[User]/AppData/Roaming/Godot/app_userdata/ClimbToHeaven/
Linux: ~/.local/share/godot/app_userdata/ClimbToHeaven/
macOS: ~/Library/Application Support/Godot/app_userdata/ClimbToHeaven/

File: persistent_upgrades.save
```

### **Save Data Structure**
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

### **Save Triggers**
- After purchasing upgrade
- After resetting upgrades
- After earning souls from run completion/death

### **Load Timing**
- On PersistentUpgradeManager._ready() (autoload init)
- Before main menu appears
- Data immediately available

### **Backup Strategy**
Currently none. Future consideration:
- Backup save before writing
- Validate JSON before overwriting
- Cloud sync option

---

## ⚡ **Performance Considerations**

### **Optimization Strategies**

#### **1. Object Pooling**
**Current:** Not implemented  
**Future:** Pool enemies and projectiles  
**Benefit:** Reduce GC pressure in long runs

#### **2. Spatial Partitioning**
**Current:** Godot's built-in collision  
**Future:** Quadtree for enemy queries  
**Benefit:** Faster nearest-enemy searches for homing

#### **3. Deferred Calls**
**Used:** check_wave_completion() called deferred  
**Benefit:** Avoid checking during physics step  
**Pattern:** Use .call_deferred() for checks after deletions

#### **4. Scene Tree Queries**
**Pattern:** get_tree().get_nodes_in_group()  
**Optimization:** Cache results when possible  
**Consideration:** Avoid in _physics_process()

#### **5. Constant Loading**
**Pattern:** Load once at startup, cache in memory  
**Benefit:** No file I/O during gameplay  
**Implementation:** ConstantsManager

#### **6. Signal Usage**
**Pattern:** Connect signals once, disconnect on free  
**Benefit:** Avoid memory leaks  
**Consideration:** Too many signals can impact performance

---

### **Performance Metrics**

#### **Target Performance:**
- 60 FPS stable
- 100+ enemies on screen
- 50+ projectiles active
- No stuttering on wave complete

#### **Known Bottlenecks:**
- Creating many enemies rapidly (burst spawns)
- Homing projectiles (nearest-enemy search)
- Geometry bonus calculations per enemy

#### **Profiling Points:**
- Enemy spawn rate
- Projectile trajectory calculations
- UI updates
- Signal emissions

---

## **Future Scalability**

### **Planned Extensions**

#### **1. New Enemy Types**
**Process:**
1. Create JSON in `/data/enemies/`
2. No code changes needed
3. EnemyManager auto-loads
4. Optionally add to wave pools

**Scalability:** Unlimited enemy types

---

#### **2. New Upgrade Types**
**Process:**
1. Add constant to `game_constants.json`
2. Add upgrade function to GameManager
3. Add UI button in ui.tscn
4. Connect signal

**Scalability:** Easy to add, limited by UI space

---

#### **3. New Persistent Upgrades**
**Process:**
1. Add to `persistent_upgrades.json`
2. Implement in PersistentUpgradeManager
3. Apply in relevant system
4. UI auto-generates

**Scalability:** Unlimited upgrades, UI scrolls

---

#### **4. Boss Enemies**
**Consideration:**
- Use EnemyData with high HP
- Add boss-specific behaviors in enemy.gd
- Use signals for phase transitions
- Consider separate scene for complex bosses

---

#### **5. Multiplayer**
**Consideration:**
- GameManager would need synchronization
- Enemy spawning needs authority
- Use RPC for actions
- Consider dedicated server

---

#### **6. Modding Support**
**Current Foundation:**
- JSON-driven design
- Resource-based data
- Autoload managers

**Future:**
- Mod folder structure
- Override system
- Custom enemy/projectile types
- Lua scripting layer

---

### **Technical Debt**

#### **Identified Issues:**
1. No object pooling
2. Nearest-enemy search not optimized
3. No save backup system
4. Hardcoded UI layout (doesn't scale to many upgrades)
5. No analytics/telemetry
6. No replay system
7. No tutorial system

#### **Refactoring Priorities:**
1. **High:** Object pooling for projectiles
2. **Medium:** Spatial partitioning for enemies
3. **Medium:** Save backup system
4. **Low:** Dynamic UI generation
5. **Low:** Analytics framework

---

## **Additional Resources**

### **Documentation Files**
- **INDEX.md** - Documentation index
- **README.md** - Project overview
- **CODE_REVIEW.md** - Code quality review (28 issues)
- **CONFIG_SYSTEM.md** - Configuration details
- **ENEMY_SYSTEM.md** - Enemy architecture
- **PERSISTENT_UPGRADE_SYSTEM.md** - Meta-progression
- **PROJECTILE_TRAJECTORY_SYSTEM.md** - Projectile system
- **WAVE_SPAWNING.md** - Wave mechanics

### **External Resources**
- Godot Documentation: https://docs.godotengine.org
- GDScript Style Guide: Use snake_case, type hints
- JSON Specification: https://www.json.org

---

## **Conventions**

### **Naming Conventions**
- **Variables:** snake_case (e.g., `enemy_health`)
- **Functions:** snake_case (e.g., `spawn_enemy()`)
- **Constants:** UPPER_SNAKE_CASE (e.g., `MAX_HEALTH`)
- **Classes:** PascalCase (e.g., `EnemyData`)
- **Signals:** snake_case (e.g., `health_changed`)
- **Nodes:** PascalCase (e.g., `SpawnTimer`)

### **File Naming**
- **Scenes:** snake_case.tscn (e.g., `main_menu.tscn`)
- **Scripts:** snake_case.gd (e.g., `level_manager.gd`)
- **JSON:** snake_case.json (e.g., `game_config.json`)
- **Resources:** snake_case.gd (e.g., `enemy_data.gd`)

### **Code Style**
- Use type hints: `var health: int = 100`
- Document complex functions
- Group related code
- Use signals for communication
- Avoid magic numbers (use constants)
- Keep functions under 50 lines
- One responsibility per function

---

## **Summary**

### **Architecture Strengths**
- ✅ Clear separation of concerns
- ✅ Data-driven design
- ✅ Highly configurable
- ✅ Signal-based communication
- ✅ Modular system design
- ✅ Resource-based data structures
- ✅ Persistent progression system
- ✅ Comprehensive documentation

### **Key Takeaways**
1. **Managers** handle state, **Entities** handle behavior
2. **JSON** controls balance, **Code** implements logic
3. **Signals** connect systems loosely
4. **Constants** eliminate magic numbers
5. **Resources** provide type safety
6. **Save system** enables meta-progression
7. **Documentation** ensures maintainability

---

**End of Architecture Documentation**

For specific system details, see individual documentation files in `/docs/`.  
For implementation questions, refer to inline code comments.  
For balance tuning, edit JSON files in `/data/`.

---
