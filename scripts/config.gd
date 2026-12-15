class_name Config
extends RefCounted
## Every tweakable number in one place. Change a value, save, and press Play.

# Map
const MAP_W := 64
const MAP_H := 64
const LEVEL_SEED := 1234
const WALL_HEIGHT := 1.5        # height of rock blocks, in tiles

# Economy
const START_OFFERINGS := 500
const GOLD_PER_VEIN := 100      # Offerings from digging out one gold tile

# Acolytes
const START_ACOLYTES := 4
const ACOLYTE_SPEED := 3.0      # tiles per second
const DIG_TIME := 2.0           # seconds for one Acolyte to dig one rock tile
const MAX_DIGGERS := 3          # Acolytes that can dig the same tile together
const GOLD_DIG_TIME := 3.5      # seconds to dig one gold tile
const CLAIM_TIME := 1.5         # seconds to claim one dirt tile
const FORTIFY_TIME := 3.0       # seconds for an idle Acolyte to fortify one wall
const FORTIFIED_DIG_TIME := 5.0 # seconds to dig through a fortified wall

# Zeus
const ZEUS_SPEED := 2.5

# Camera
const CAMERA_PITCH_DEG := 55.0
const CAMERA_ZOOM_MIN := 6.0
const CAMERA_ZOOM_MAX := 30.0
const CAMERA_ZOOM_DEFAULT := 14.0
const CAMERA_PAN_SPEED := 14.0
const CAMERA_ROTATE_SPEED := 90.0  # degrees per second while Q or E is held
const EDGE_SCROLL_MARGIN := 8   # pixels from the window edge

# Storage
const THRONE_STORE := 1000       # Offerings the Throne holds on its own
const TREASURY_TILE_STORE := 500 # extra Offerings per Treasury tile

# Faith
const THRONE_FAITH_RATE := 0.3   # Faith per second from the Throne
const ORACLE_FAITH_RATE := 1.5   # Faith per second per praying Oracle

# Followers arriving
const ARRIVAL_INTERVAL := 20.0   # seconds between arrival checks
const HOPLITE_BARRACKS_MIN := 1  # Barracks tiles needed to attract Hoplites
const ORACLE_SHRINE_MIN := 9     # Shrine tiles needed to attract Oracles

# Follower needs
const START_MOOD := 70.0
const HUNGER_RATE := 1.0         # hunger gained per second (0-100)
const HUNGRY_AT := 70.0
const STARVING_AT := 90.0
const MEAL_FILL := 70.0
const EAT_TIME := 3.0
const GROVE_GROW_TIME := 15.0    # seconds between olives dropping from each Olive Grove tree
const GROVE_MAX_OLIVES := 3      # olives each tree leaves lying around before it stops dropping
const TIRE_RATE := 0.6           # energy lost per second (100-0)
const TIRED_AT := 25.0
const SLEEP_RATE := 8.0          # energy regained per second asleep
const WORK_SESSION := 12.0       # seconds of training or praying before rethinking

# Wages and mood
const PAYDAY_INTERVAL := 120.0
const PAID_MOOD_BOOST := 10.0
const UNPAID_MOOD_HIT := 35.0
const CONTENT_MOOD_RATE := 0.3   # mood per second when needs are met
const STARVING_MOOD_RATE := -2.0
const NO_BED_MOOD_RATE := -0.5
const ZEUS_AURA_RADIUS := 3.0    # tiles
const ZEUS_MOOD_RATE := 1.5      # extra mood per second near Zeus
