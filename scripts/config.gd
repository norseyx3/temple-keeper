class_name Config
extends RefCounted
## Every tweakable number in one place. Change a value, save, and press Play.

# Map
const MAP_W := 64
const MAP_H := 64
const LEVEL_SEED := 1234
const WALL_HEIGHT := 1.5        # height of rock blocks, in tiles
const WALL_INSET := 0.094       # fortified walls: columns sit 3 px back between a jutting cap and base (v0.4.172)

# Economy
const START_OFFERINGS := 500
const GOLD_PER_VEIN := 70       # Offerings from digging out one gold tile
const GOLD_VEINS := 22           # random gold seams on the map

# Acolytes
const START_ACOLYTES := 4
const ACOLYTE_SPEED := 2.8      # tiles per second
const DIG_TIME := 2.7           # seconds for one Acolyte to dig one rock tile
const MAX_DIGGERS := 3          # Acolytes that can dig the same tile together
const GOLD_DIG_TIME := 4.6      # seconds to dig one gold tile
const ORICHALCUM_GOLD := 40      # Offerings per chunk from an orichalcum seam, which never runs out
const ORICHALCUM_DIG_TIME := 5.2 # seconds to mine one chunk
const CLAIM_TIME := 2.0         # seconds to claim one dirt tile
const FORTIFY_TIME := 4.0       # seconds for an idle Acolyte to fortify one wall
const FORTIFIED_DIG_TIME := 6.5 # seconds to dig through a fortified wall

# Zeus
const ZEUS_SPEED := 2.5

# Camera
const CAMERA_PITCH_DEG := 55.0          # classic view (Options)
const CAMERA_PITCH_CLOSE := 42.0        # close view, the default since v0.4.363: lower, so walls stand up like Dungeon Keeper's
const CAMERA_ZOOM_CLOSE := 9.0          # close view's starting distance (classic: CAMERA_ZOOM_DEFAULT)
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
const ORACLE_FAITH_RATE := 0.75  # Faith per second per praying Oracle

# Followers arriving
const ARRIVAL_INTERVAL := 32.0   # seconds between arrival checks
const HOPLITE_BARRACKS_MIN := 1  # Barracks tiles needed to attract Hoplites
const ARCHER_RANGE_MIN := 6      # Archery Range tiles needed to attract Archers
const STATUE_RADIUS := 4.0       # followers this close to a Statue of Zeus...
const STATUE_MOOD_RATE := 0.4     # ...gain this much mood per second
const TILE_BASE_WEIGHT := {"rock": 15}   # art variants: base look's share vs 1 per variant (rare rock oddities)
const ROOM_EFF_MIN := 0.75       # room multiplier for a sprawling, open room...
const ROOM_EFF_MAX := 1.25       # ...and for a neat rectangle walled in (doors count as wall)
const STATUE_FAITH := 0.05        # Faith per second from each statue tile
const SPIKES_DAMAGE := 45.0       # Spike Trap: hurts every Tidecaller on the tile...
const SPIKES_REARM := 6.0         # ...then needs this long to reset
const GAZE_STUN := 4.0            # Gorgon's Gaze: stuns Tidecallers within GAZE_RADIUS tiles...
const GAZE_RADIUS := 1.6
const GAZE_REARM := 15.0          # ...then rests this long
const ORACLE_SHRINE_MIN := 9     # Shrine tiles needed to attract Oracles
const CYCLOPS_THRONE_FACTOR := 1.5   # Cyclopes smash Poseidon's Throne half again as hard as Hoplites
const OFF_ROOM_EFF := 0.5        # followers working a room that isn't their own work at this pace (v0.4.143)
const WORK_ROOMS := [3, 4, 7, 11, 2]   # rooms anyone can work in: Shrine, Barracks, Range, Forge, Grove
const ROOM_XP := {4: 1.0, 7: 0.7}     # XP per second of work: Barracks fastest, Range next...
const ROOM_XP_OTHER := 0.4            # ...any other room
const RESEARCH_RATE := 0.8       # Shrine research points per second of full-pace work
const MASONRY_CHANCE := 0.5      # an idle Cyclops with everyone armed rebuilds a wall... (v0.4.140)
const MASONRY_TIME := 20.0       # ...in this many seconds of work
const CYCLOPEAN_MULT := 2.0      # Cyclopean walls take this many times longer to break
const CYCLOPS_FORGE_MIN := 9      # Forge tiles needed to attract Cyclopes
const FORGE_ARMS_TIME := 40.0     # Cyclops-seconds of forging to make one set of Bronze Arms
const ARMS_DAMAGE := 0.25         # Bronze Arms: +25% damage...
const ARMS_HP := 0.2              # ...and +20% health
const ORACLE_MEND := 6.0          # Oracles heal the most wounded friend nearby this much...
const ORACLE_MEND_EVERY := 2.5    # ...this often...
const ORACLE_MEND_RADIUS := 3.0   # ...within this many tiles (v0.4.74)
const KITE_DISTANCE := 1.3        # Archers and Oracles step back from melee foes this close...
const KITE_COOLDOWN := 1.4        # ...at most this often, so they still shoot (v0.4.75)
const SENTRY_AGGRO_MULT := 1.6   # followers on a Sentry Post spot foes this much further away (v0.4.78)
const STORM_STRIKE_LEVEL := 3     # from this level Zeus's blows sometimes arc to more foes...
const STORM_STRIKE_EVERY := 3     # ...every third hit...
const STORM_STRIKE_JUMPS := 2     # ...jumping to up to two more...
const STORM_STRIKE_RANGE := 3.0   # ...within this many tiles of each other...
const STORM_STRIKE_SHARE := 0.5   # ...for half his damage (v0.4.79)
const HERO_BONUS := 0.1           # Heroes (top-level followers): +10% health and damage (v0.4.80)
const HERO_NAMES := ["Theron", "Kallias", "Myrrine", "Lysandra", "Damon", "Xanthe", "Nikandros", "Phaidra",
	"Arkas", "Eudora", "Timon", "Ione", "Kleon", "Thaleia", "Melanthe", "Doros", "Chloris", "Iason", "Peleia", "Stratos"]
## Wishes (v0.4.300): now and then a follower asks for something; granting it lifts everyone.
const MEAT_SHIELD_RADIUS := 1.2   # a follower this close to Zeus...
const MEAT_SHIELD_SHARE := 0.3    # ...takes this share of each blow meant for him (v0.4.313)
const SACRIFICE_FAITH := 40   # Faith per level when you sacrifice your own follower (X while holding one, v0.4.306)
const SACRIFICE_MOOD := 3.0   # everyone else's mood dips a little
const WISH_EVERY := 420.0   # seconds between wishes
const WISH_TIME := 180.0    # seconds to grant one
const WISH_SNUB := 10.0     # mood the one who prayed loses if ignored
const WISH_MOOD_ALL := 10.0
const WISH_MOOD_SELF := 25.0
## Friendships (v0.4.299): followers who spend time together may become friends.
const FRIEND_EVERY := 60.0      # seconds between tries
const FRIEND_CHANCE := 0.35     # chance a try makes friends, if a pair is close enough
const FRIEND_RADIUS := 3.0      # tiles: close enough to befriend, and to cheer each other up
const FRIEND_MOOD := 0.15       # mood per second while near their friend
const FRIEND_GRIEF := 25.0      # mood lost when a friend dies...
const FRIEND_VENGEANCE := 12.0  # ...but they fight with Divine Favor this many seconds
const HERO_EPITHETS := ["the Unbroken", "Bronzehand", "of the Long Spear", "Stormborn", "the Watchful",
	"Tidebane", "the Steadfast", "Oakheart", "the Bright", "Thunder-Blessed", "the Patient", "Shieldwall"]
const LOST_BAND_KINDS := [2, 0]   # Follower kinds of the lost pilgrim bands (Archer, Hoplite)...
const LOST_BAND_SIZE := 2         # ...and how many wait in each chamber (v0.4.81)
const DROP_SHOCK_RADIUS := 1.8    # a follower dropped among Tidecallers stuns those this close...
const DROP_SHOCK_STUN := 1.2      # ...for this long...
const DROP_SHOCK_COOLDOWN := 4.0  # ...at most this often (v0.4.82)
const FIRE_TIME := 6.0            # Greek Fire: the spot burns this long...
const FIRE_DPS := 14.0            # ...hurting every Tidecaller in it this much a second...
const FIRE_RADIUS := 1.3          # ...within this many tiles of the trap...
const BOULDER_DAMAGE := 70.0      # Rolling Boulder: crushes every Tidecaller in its path (v0.4.117)
const BOULDER_SPEED := 5.0        # tiles a second
const BOULDER_RANGE := 12         # rolls at most this far, stopping at the first wall
const BOULDER_REARM := 35.0
const FIRE_REARM := 20.0          # ...then the jar refills (v0.4.85)
const ACOLYTE_RANK_WORK := [0.0, 120.0, 300.0, 600.0]   # seconds of work for Acolyte ranks 1-4...
const ACOLYTE_RANK_GAIN := 0.12   # ...each rank works 12% faster (v0.4.86)
const AMBROSIA_CHANCE := 0.04     # a Grove olive is golden ambrosia this often: full heal, rest and mood...
const AMBROSIA_MOOD := 25.0       # ...plus this much mood (v0.4.87)
const THRONE_HEAL_RADIUS := 2.6   # followers this close to the Throne's centre and not fighting...
const THRONE_HEAL_RATE := 2.0     # ...heal this much a second (v0.4.87)
const SPOILS_GOLD := 25            # gold a slain raider leaves on the floor for Acolytes to gather (v0.4.118)
const SPOILS_RANGE := 30.0         # Acolytes walk this far for it
const OFFER_FAITH := 120           # Faith for a captive offered up at a Shrine (v0.4.115)
const RANSOM_GOLD := 180          # a captive laid on your Throne is ransomed for this much (v0.4.89)
const MENTOR_BONUS := 1.5     # training speed with a veteran drilling nearby (v0.4.111)
const MENTOR_GAP := 2         # ...who is at least this many levels higher
const MENTOR_RADIUS := 3.5
const BRAWL_MOOD := 18.0      # below this mood a follower may pick a fight (v0.4.108)
const BRAWL_CHANCE := 0.04    # per second
const BRAWL_RADIUS := 1.4
const BRAWL_DAMAGE := 8.0
const BRAWL_MOOD_HIT := 4.0
const NEED_ANGRY_MOOD := 25.0     # below this mood a follower shows "Angry" over their head (v0.4.90)
const AEGIS_AURA_LEVEL := 5       # from this Zeus level, followers near him...
const AEGIS_AURA_RADIUS := 3.0    # ...within this many tiles...
const AEGIS_AURA_GUARD := 0.15    # ...take 15% less damage (v0.4.92)
const SEPARATION_DIST := 0.55     # fighting followers closer than this nudge apart...
const SEPARATION_SPEED := 1.5     # ...at up to this speed (v0.4.94)
const DEFEND_RADIUS := 14.0       # when the Throne is attacked, healthy followers this close rush to it...
const DEFEND_TIME := 15.0         # ...for this long (v0.4.102)
const SENTRY_ARCHER_RANGE := 1.5  # Archers on a Sentry Post reach this much further
const CYCLOPS_DAZE_EVERY := 3     # every third Cyclops blow...
const CYCLOPS_DAZE := 1.0         # ...dazes the foe this long (v0.4.104)
const SUPPLICANT_PROMOTE_LEVEL := 3   # Supplicants this level become a proper follower once a room calls them (v0.4.106)
const PHALANX_RADIUS := 1.6       # Hoplites this close to each other lock shields...
const PHALANX_GUARD := 0.15       # ...taking 15% less damage per neighbour...
const PHALANX_MAX := 2            # ...counting up to two (so up to 30% less)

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
const PAYDAY_INTERVAL := 200.0
const EVENT_GAP := 60.0   # seconds between trials, prayers and omens (v0.4.326)
const HAND_MAX := 8   # most things the hand can hold at once, like Dungeon Keeper (v0.4.323)
const WAGE_PER_LEVEL := 0.2   # each level above 1 adds 20% to a follower's wage (v0.4.332)
const WAGE_WALK_TIME := 40.0   # seconds followers have to fetch their wage from the Treasury (v0.4.322)
const PAID_MOOD_BOOST := 10.0
const UNPAID_MOOD_HIT := 35.0
const CONTENT_MOOD_RATE := 0.3   # mood per second when needs are met
const STARVING_MOOD_RATE := -2.0
const NO_BED_MOOD_RATE := -0.5
const ZEUS_LEVEL_KILLS := [3, 8, 15, 25]   # Zeus's own kills needed for levels 2-5
const ZEUS_LEVEL_GAIN := 0.15                # +15% hp and damage per level
const ZEUS_AURA_RADIUS := 3.0    # tiles
const ZEUS_MOOD_RATE := 1.5      # extra mood per second near Zeus

# Combat stats: hp, damage per hit, reach in tiles, seconds between hits
const ACOLYTE_STATS := [40.0, 3.0, 1.3, 1.2]
const HOPLITE_STATS := [100.0, 12.0, 1.4, 1.0]
const ORACLE_STATS := [60.0, 7.0, 3.5, 1.4]   # weak ranged magic
const CYCLOPS_STATS := [170.0, 15.0, 1.4, 1.5]   # big, slow, hits hard
const ARCHER_STATS := [70.0, 10.0, 4.5, 1.2]  # bows: fragile, hit from afar
const CENTAUR_STATS := [120.0, 11.0, 1.4, 1.0]  # fast lancers from the Grove (v0.4.119)
const CENTAUR_CHARGE := 2.0   # first blow in a fight hits this many times as hard
const CENTAUR_GROVE_MIN := 12  # Olive Grove tiles that bring Centaurs
const CENTAUR_TEND := 1.0      # a tending Centaur adds this many olive-drops per GROVE_GROW_TIME
const ZEUS_STATS := [300.0, 25.0, 1.6, 0.9]   # about three Hoplites
const FEED_HEAL := 40.0          # hp an olive restores
const SLEEP_HEAL_RATE := 3.0     # hp per second asleep
# Omens: a random event every few minutes, mostly good, sometimes not.
const OMEN_FIRST := 240.0
const OMEN_INTERVAL := [480.0, 720.0]
const FESTIVAL_TIME := 60.0      # Festival of Zeus: Oracles pray twice as hard...
const FESTIVAL_MOOD := 20.0      # ...and every follower cheers up this much
const HARVEST_OLIVES := 8
const CALM_SEAS_DELAY := 60.0    # the next raid comes this much later
const STORM_SURGE_HURRY := 45.0  # ...or this much sooner
const FLEE_HP := {0: 0.2, 1: 0.3, 2: 0.3, 3: 0.4, 4: 0.15, 5: 0.25}   # followers break off a fight below this share of hp (Hoplite, Oracle, Archer, Supplicant)...
const FLEE_TIME := 6.0           # ...and ignore enemies this long while they run to bed
const WOUNDED_REST_HP := 0.5     # out of combat, followers below this share of hp go to bed to heal

# Zeus and the Throne
const THRONE_HP := 1500.0
const RESPAWN_FIRST := 180.0     # seconds before Zeus returns after his first death
const RESPAWN_STEP := 60.0       # extra seconds for each later death
const RESPAWN_MAX := 300.0

# Powers (Faith cost). Cast within POWER_NEAR_ZEUS tiles of Zeus for POWER_NEAR_DISCOUNT off.
const POWER_NEAR_ZEUS := 4.0
const POWER_NEAR_DISCOUNT := 0.5
const LIGHTNING_COST := 50
const LIGHTNING_DAMAGE := 60.0
const FOLLOWER_THRONE_FACTOR := 0.35    # followers chip at thrones; a god (Zeus) does full damage
const LIGHTNING_THRONE_FACTOR := 0.25   # thrones are warded: lightning does a quarter damage to them
const SUMMON_COST := 40          # Summon Acolyte costs this...
const SUMMON_COST_STEP := 20     # ...plus this for every Acolyte you already have
const START_FAITH := 1000.0      # Faith in the bank at the start (doesn't count toward unlocking powers)
const ACOLYTE_GOLD_CAP := 600    # an Acolyte carrying this much gold drops it off before anything else
const FAVOR_COST := 80
const FAVOR_TIME := 30.0
const FAVOR_BOOST := 1.5         # damage and work while favoured
const FAVOR_SPEED := 1.3
const THUNDERCLAP_COST := 150
const THUNDERCLAP_RADIUS := 2.5
const THUNDERCLAP_STUN := 5.0

# The rival faith (Poseidon's Tidecallers)
const RIVAL_THRONE_HP := 12000.0
# Later temples (after a victory, "Next temple"): each level makes the Tidecallers tougher.
const LEVEL_ENEMY_GAIN := 0.15     # +15% enemy hp and damage per level
const LEVEL_THRONE_GAIN := 0.25    # +25% Poseidon's Throne hp per level
const LEVEL_RAID_SPEEDUP := 0.12   # raids come 12% sooner per level
const LEVEL_EXTRA_GUARDS := 1      # extra starting guards per level

# Relics: one-off treasures in buried chambers. An Acolyte claiming the tile finds it.
const RELICS := {
	"fleece":  {"name": "Golden Fleece",     "text": "+1,500 gold"},
	"laurel":  {"name": "Laurel of Victory", "text": "every follower gains a level"},
	"amphora": {"name": "Amphora of Plenty", "text": "olives spill across the temple"},
	"sandals": {"name": "Winged Sandals",    "text": "the whole map is revealed"},
}
const RELIC_GOLD := 1500
const RELIC_OLIVES := 12
const RAIDER_STATS := [90.0, 10.0, 1.3, 1.0]
const PRIEST_STATS := [60.0, 4.0, 1.3, 1.5]
const HOOK_EVERY := 3      # every third Harpooner throw hooks the target... (v0.4.130)
const HOOK_PULL := 1.5     # ...and drags it this many tiles closer
const HARPOONER_STATS := [65.0, 9.0, 4.0, 1.4]   # throws harpoons from range
const SUPPLICANT_STATS := [55.0, 5.0, 1.3, 1.2]   # humble walk-ins: weak, cheap, pray a little
const SUPPLICANT_FAITH_RATE := 0.15   # Faith per second per praying Supplicant
const SUPPLICANT_SPACE := 6           # free claimed tiles (no room on them) needed per Supplicant
const SUPPLICANT_MAX := 6
const DIGGER_STATS := [50.0, 3.0, 1.2, 1.5]      # Tide Diggers: Poseidon's workers, barely fight
const RIVAL_DIGGERS := 2           # how many Tide Diggers Poseidon keeps busy...
const RIVAL_DIGGER_RESPAWN := 120.0  # ...replacing a lost one after this long
const RIVAL_GROWTH_RADIUS := 11.0  # they dig and claim out to this many tiles from his Throne
const DIGGER_DIG_TIME := 4.0
const DIGGER_CLAIM_TIME := 2.5
const SIREN_STATS := [55.0, 4.0, 3.5, 2.6]    # Sirens: frail singers from range...
const ORACLE_WARD_RADIUS := 3.0   # units this close to an Oracle resist Siren song (v0.4.133)
const SIREN_TRANCE := 2.0                     # ...whose song freezes a follower this long
const RAID_SIRENS_FROM := 4                   # Sirens join raids from this raid on...
const RAID_MAX_SIRENS := 2                    # ...one more every fourth raid, up to this
const RIDER_STATS := [80.0, 9.0, 1.3, 1.1]    # Hippocamp Riders: fast lancers...
const RIDER_SPEED_MULT := 1.6                 # ...this much faster than other Tidecallers...
const RIDER_HUNT_MULT := 1.5                  # ...who spot Acolytes from further away and go for them first
const RAID_RIDERS_FROM := 4                   # Riders join raids from this raid on...
const RAID_MAX_RIDERS := 2                    # ...one more every third raid, up to this (v0.4.88)
const HERO_INSPIRE := 0.1       # followers near a Hero fight and work 10% harder (v0.4.124)
const HERO_INSPIRE_RADIUS := 3.5
const VENGEANCE_RADIUS := 8.0   # followers this close to a fallen Hero... (v0.4.132)
const VENGEANCE_TIME := 20.0    # ...fight with Divine Favor this long
const GIFT_EVERY := 300.0       # pilgrims leave gifts at an owned Gate this often (v0.4.134)
const GIFT_PER_RENOWN := 0.5
const GIFT_MAX := 250
const DEFECT_RENOWN := 150      # from this Renown, a raider in each raid may defect on arrival... (v0.4.138)
const DEFECT_MAX_CHANCE := 0.5  # ...with chance Renown/1000, at most this
const GAZE_PETRIFY_HP := 0.25   # Gorgon's Gaze turns Tidecallers below this share of hp to stone (v0.4.142)
const RENOWN_PETRIFIED := 5     # each stone Tidecaller adds this much Renown
const RENOWN_STEP := 120        # Renown per extra level for newly arriving followers (v0.4.123)
const RENOWN_MAX_BONUS := 2     # ...up to level 3
const RENOWN_STATUE := 10
const RENOWN_HERO := 25
const RENOWN_RELIC := 30
const MINOTAUR_STATS := [420.0, 24.0, 1.5, 1.4]   # a beast in a buried lair: guards it, never raids (v0.4.122)
const MINOTAUR_AGGRO := 3.5      # wakes when something comes this close
const MINOTAUR_LEASH := 7.0      # gives up a chase this far from its lair
const MINOTAUR_GOLD := 400       # treasure it guarded, left as spoils
const MINOTAUR_FAITH := 150
const HELP_RADIUS := 10.0        # followers this close come to help one of yours under attack (v0.4.129)
const CHASE_LEASH := 12.0        # followers give up a chase beyond this distance
const HELP_EVERY := 3.0         # seconds between alarms for the same attacker
const LAUREL_SWIFT := 900       # a win under this many seconds earns the Swift laurel (v0.4.128)
const LEAP_COST := 50             # Lightning Leap: Zeus strikes down anywhere he can see (v0.4.127)
const LEAP_COOLDOWN := 45.0
const LEAP_STUN_RADIUS := 2.0
const LEAP_STUN := 1.5
const HOME_GUARD_RADIUS := 14.0  # the raid warning notes when no fighter is this close to your Throne (v0.4.126)
const LAST_STAND_AT := 0.25     # Poseidon recalls his raiders when his Throne falls below this (v0.4.125)
const LAST_STAND_GUARDS := 2   # ...and gains this many fresh guards
const WYRM_STATS := [650.0, 28.0, 1.9, 1.7]   # the Tidewyrm: rises once to guard a half-broken Throne (v0.4.93)
const WYRM_AT := 0.5                           # ...when Poseidon's Throne falls below this share of its hp
const WYRM_FAITH := 250                        # Faith for slaying it
const DESECRATE_TIME := 8.0     # seconds a Tide Priest needs at your Pilgrim Gate to defile it (v0.4.95)
const BREAKER_STATS := [110.0, 8.0, 1.3, 1.6]  # Wall Breakers: tough, slow swing, smash walls
const BREAKER_FORTIFIED_TIME := 20.0   # seconds for a Wall Breaker to smash a fortified wall
const RAID_BREAKERS_FROM := 5          # Wall Breakers join raids from this raid on...
const RAID_MAX_BREAKERS := 2           # ...one more every third raid, up to this
const TRIAL_FIRST := 240.0          # first Trial of Zeus (a timed side goal), seconds into a level (v0.4.109)
const TRIAL_EVERY := 420.0          # gap between trials
const TRIAL_TIME := {"slay": 240.0, "gold": 180.0, "convert": 300.0, "build": 180.0, "repel": 300.0}
const TRIAL_GOLD := 400
const TRIAL_FAITH := 150
const TRIAL_REWARD_GOLD := 300
const ENEMY_FLEE_HP := 0.2         # raiders below this share of hp run home (v0.4.110)
const ENEMY_FLEE_KINDS := [0, 1, 3, 6, 7]   # Raider, Priest, Harpooner, Siren, Rider (not Breakers, Diggers, Poseidon, Wyrm)
const ZEUS_KILL_MOOD := 4.0        # mood for followers near Zeus when he slays a foe (v0.4.120)
const ENEMY_HOME_REGEN := 3.0       # hp/s for a Tidecaller resting at home
const RUIN_ROOMS := [3, 4]          # ancient 3x3 rooms buried in the rock: a Shrine and a Barracks (v0.4.113)
const REPEL_FAITH := 30             # Faith when a whole raid is slain or captured (v0.4.107)
const REPEL_FAITH_STEP := 10        # ...plus this much per raid repelled before
const REPEL_MOOD := 10.0            # every follower cheers
const RAID_THIEVES_FROM := 3          # from this raid on, one raider is a Tide Thief...
const THIEF_LOOT := 250                # ...who grabs up to this many Offerings from a Treasury
const RAID_HARPOONERS_FROM := 4   # harpooners join raids from this raid on...
const RAID_MAX_HARPOONERS := 3    # ...one more every second raid, up to this
const POSEIDON_STATS := [450.0, 26.0, 1.6, 0.9]
const PRIEST_HEAL := 10.0        # hp per heal
const PRIEST_HEAL_RANGE := 3.5
const ENEMY_SPEED := 2.3
const ENEMY_DIG_TIME := 3.0      # seconds for a raider to dig one rock tile
const TRAIN_COST := 0.5          # Offerings per second for each Hoplite or Archer training in their room
const DORM_COMFORT_MOOD := 0.5   # mood/s while asleep: +0.5 in a 125% Dormitory, -0.5 in a 75% one
const REPAIR_RATE := 0.6        # an Acolyte shoring up a wall undoes 0.6s of a raider's hammering per second
const MAX_REPAIRERS := 2        # Acolytes that can shore up one wall
const NON_HOPLITE_THRONE_FACTOR := 0.4   # Oracles, Archers and Supplicants chip at Poseidon's Throne for less (v0.4.62)
const ENEMY_FORTIFIED_DIG_TIME := 90.0   # one raider needs 1.5 minutes per fortified wall (ian, v0.4.54)
const ENEMY_DOOR_BREAK_TIME := 25.0  # seconds for a raider to smash a Bronze Door
const RAID_FIRST := 540.0        # seconds until the first raid
const RAID_INTERVAL := 260.0     # gap between raids at the start...
const RAID_INTERVAL_STEP := 10.0 # ...shrinking by this much each raid...
const RAID_INTERVAL_MIN := 150.0 # ...down to this
const RAID_MAX_RAIDERS := 6      # raids stop growing here...
const RAID_MAX_PRIESTS := 2      # ...and here
const RIVAL_GUARDS := 6          # raiders guarding Poseidon's temple from the start
const RIVAL_GUARDS_MAX := 12     # the garrison grows by one every GARRISON_INTERVAL, up to this
const GARRISON_INTERVAL := 120.0  # how often Poseidon replaces or adds a guard
const KILL_FAITH := 10.0         # Faith for each enemy killed

# Fighting
const AGGRO_RANGE := 6.0         # tiles: followers notice enemies this close
const ORACLE_AGGRO_RANGE := 5.0
const ACOLYTE_FIGHT_RANGE := 1.4 # Acolytes only fight what's next to them
const ACOLYTE_FLEE_RANGE := 3.5  # ...and run to Zeus (or the Throne) when an enemy comes this close
const ZEUS_AGGRO_RANGE := 3.0
const ZEUS_GUARD_RANGE := 6.0   # how far Zeus reaches out when guarding a spot (G)
const ZEUS_PRESENCE_BOOST := 1.25 # your units near Zeus work and fight this much harder
const ENEMY_AGGRO_RANGE := 4.0
const GUARD_AGGRO_RANGE := 7.0
const HOME_DEFENSE := 0.8        # your units take this much damage on your own floor

# Levels (v0.4.1): training or praying earns xp, kills earn more
const LEVEL_XP := [0.0, 45.0, 120.0, 225.0, 375.0, 600.0]   # xp needed for levels 1 to 6
const LEVEL_HP_GAIN := 0.12      # +12% max hp per level
const LEVEL_DAMAGE_GAIN := 0.15  # +15% damage per level
const LEVEL_FAITH_GAIN := 0.15   # Oracles pray 15% better per level
const KILL_XP := 15.0

# Zeus's retinue (v0.4.1)
const RALLY_RADIUS := 3.0        # followers this close follow Zeus when he moves
const RALLY_TIME := 25.0         # seconds they keep following
const DROP_NEAR_ZEUS := 2.5      # followers can be dropped on any open floor this close to Zeus

# Penitentiary (v0.4.2): defeated Tidecallers can be captured and converted
const CAPTIVE_URGENT := 45.0     # with this many seconds left, carrying a captive comes before fortifying (v0.4.333)
const CAPTIVE_TIME := 75.0       # seconds a knocked-out raider lies there before dying (40 before the v0.4.316 slowdown; 75 since v0.4.333)
const PREACH_CHANCE := 0.35        # an Oracle with captives to preach to goes to them this often (v0.4.112)
const PREACH_MULT := 2.0           # conversion speed while an Oracle preaches beside the cell
const CONVERT_TIME := 90.0       # seconds in a Penitentiary cell before joining your faith
const ENSLAVE_TIME := 45.0       # seconds to break a captive into a Bound Acolyte instead (v0.4.161)
const BOUND_WORK := 0.85         # Bound Acolytes work a little slower than willing ones

# Pace (v0.4.316, Hya: closer to Dungeon Keeper): dig, claim, arrivals, raids, research, levels
# and Poseidon's Throne were all slowed, aiming at 20-30 minutes for level 1.
# v0.4.390 (Hya: "now it feels TOO slow compared to before"): build-up, fights, raids and levels
# put back about halfway between v0.4.315 and v0.4.316. Interruptions (omens, trials...) stay calm.
const HP_PACE := 1.15      # every unit's health x this
const SWING_PACE := 1.1   # every unit's time between blows x this
const MOVE_PACE := 0.92   # every unit walks at this share of its speed
# Exploration (v0.4.3)
const FOG_OF_WAR := true          # rock you have not dug near stays dark and hides what is inside

# Sound (v0.4.4)
const SFX_VOLUME_DB := -4.0      # overall loudness of the placeholder sounds; M mutes
const MUSIC_VOLUME_DB := -8.0    # overall loudness of the music (v0.4.178)
const TUTORIAL_RAID_HOLD := 600.0  # raids wait while the tutorial runs (v0.4.184)
const DAY_LENGTH := 480.0        # Outdoors: seconds for a full day and night (v0.4.187)
const SURFACE_DECOR := true      # groves, peaks and dunes on the uncut rock (v0.4.189)
const WEATHER_INTERVAL := [420.0, 720.0]   # seconds between weather events (v0.4.190)
const WEATHER_TIME := [60.0, 100.0]        # how long one lasts
const AUTOSAVE_EVERY := 300.0   # seconds of play between autosaves (v0.4.197)
const LAVA_BURN := 0.01   # share of max health lost each second beside lava (v0.4.199)
const ICE_SLIDE := 1.4    # walking speed on frozen lakes
const STORM_BOLT_EVERY := [6.0, 12.0]   # seconds between stray bolts in a thunderstorm (v0.4.201)
const STORM_BOLT_DAMAGE := 0.6          # share of a Lightning Bolt
const NET_PORT := 24680          # LAN play (v0.4.205)
const NET_MAX_PLAYERS := 4
const NET_SNAPSHOT := 0.15       # seconds between unit snapshots to watchers
const NET_MAP_EVERY := 1.0       # seconds between full map snapshots
const COMMAND_LOG_MAX := 500      # player commands kept (v0.4.182)
const MUSIC_CHECK := 1.0         # seconds between music mood checks
const SHOW_POPS := true         # floating damage / gold / level-up numbers (v0.4.7)

# Poseidon (v0.4.13)
const POSEIDON_RAID_EVERY := 4       # Poseidon leads every 4th raid himself
const POSEIDON_RETREAT_HP := 0.35    # ...and goes home to heal below this share of his hp
const POSEIDON_HOME_REGEN := 3.0     # hp per second while at home
const SURGE_RADIUS := 2.5            # Tidal Surge: hits and stuns your units around him
const SURGE_DAMAGE := 15.0
const SURGE_STUN := 2.0
const SURGE_COOLDOWN := 15.0

# Call to Arms (v0.4.16)
const CALL_COST := 60
const CALL_TIME := 30.0

# Power unlocks (v0.4.19): lifetime Faith earned needed for each power. Others are available from the start.
const POWER_UNLOCK := {2: 150, 3: 400, 4: 700, 5: 250, 6: 200}   # Divine Favor, Thunderclap, Call to Arms, Possess, Eagle's Sight (Powers enum values)
const SIGHT_COST := 100
const SIGHT_RADIUS := 5.0
# Possess: see through a follower's eyes and fight with them yourself.
const POSSESS_COST := 0           # free since v0.4.45 (ian)...
const POSSESS_DRAIN := 0.0        # ...and Faith per second while inside
const POSSESS_BOOST := 1.3        # a possessed follower fights 30% harder
const POSSESS_TURN := 0.004       # radians per pixel of mouse movement

# Divine Prod (v0.4.20): middle-click or Ctrl+click one of your units
const PROD_TIME := 12.0        # seconds of hurrying
const PROD_BOOST := 1.4        # work and fight this much harder...
const PROD_SPEED := 1.25       # ...and walk this much faster
const PROD_DAMAGE := 4.0       # but it stings
const PROD_MOOD := 5.0         # and followers resent it a little

# Ragdoll deaths (v0.4.221): flight scales with the final blow / max health (0..1.5).
const RAGDOLLS := true
const RAGDOLL_PUSH := 4.0     # sideways speed at a blow equal to full health
const RAGDOLL_LIFT := 3.5     # upward speed at the same
const RAGDOLL_SPIN := 6.0     # extra tumble, radians per second
const RAGDOLL_REST := 6.0     # seconds a body lies still before it sinks away
const RAGDOLL_MAX := 30       # bodies on the map at once; the oldest goes first
const RAGDOLL_BOWL_SPEED := 3.0   # a body flying faster than this knocks over its own side
const RAGDOLL_BOWL_STUN := 0.8    # seconds
const RAGDOLL_BOWL_DAMAGE := 2.0  # per unit of speed
const KNOCKBACK := 12.0   # shove speed from a blow worth half the unit's health: about 0.4 tiles (v0.4.228)
