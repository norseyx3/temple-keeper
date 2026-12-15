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
