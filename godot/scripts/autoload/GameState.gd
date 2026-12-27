extends Node

# OPERATION: WAY-BACK! — V2 Unified Road-Trip Roguelike GameState
# - Simplified 2-Currency Economy: 🔧 SCRAP (crafting/upgrades/tape) + 💵 CASH ($ allowance for shops/services)
# - 30+ Tactile Named 1990s Pickups that automatically consolidate into SCRAP, CASH, or THROWABLES!
# - Full 6x6x6 Modular 2x4 Armory + Blueprint Unlocks + Dual Crafted Weapon Slots (Slot 2 & Slot 3)
# - 3 Selectable Homemade Throwables + 8 Collectible 90s Kid Relics + Car Radio Cassette Buffs
# - Authentic California Coast Landmark Odyssey (LA -> Malibu/Vasquez -> Morro Bay -> Big Sur/Bixby -> Monterey -> Golden Gate -> Avenue of the Giants Redwoods!)

signal inventory_changed()
signal stats_changed()
signal patience_stage_changed(stage: int)
signal toast_requested(text: String, color: Color)
signal loot_card_requested(item_data: Dictionary)
signal modal_state_changed(is_open: bool)
signal relic_changed()

# ---- VITAL STATS & 2 CORE CURRENCIES ----
var hearts: int = 5
var max_hearts: int = 5
var grenades: int = 2
var max_grenades: int = 5
var throwable_type: String = "fizz_bomb" # "fizz_bomb", "water_cluster", "stink_pinecone"

var scrap: int = 4   # 🔧 Universal 2x4 building/upgrading/repairing currency
var cash: int = 5    # 💵 Road-trip allowance ($ dollars & quarters) for shops, arcade & diner

# Legacy dictionary bridge kept synced so any legacy lookup never errors
var inventory: Dictionary = {
	"scrap": 4,
	"cash": 5,
	"tape": 2,
	"cardboard": 2,
	"soda": 1,
	"gizmo": 0,
	"battery": 0
}

# ---- PROGRESSION, QUESTS & RELICS ----
var searched_containers: Dictionary = {} # container_id -> true
var vendor_stock: Dictionary = {}        # offer_id -> remaining_count
var completed_events: Dictionary = {}    # event_id -> true (e.g., "found_dad_keys", "turned_in_keys", "arcade_played", "treehouse_relic_picked")

var owned_relics: Array[String] = []     # e.g. ["pog_slammer", "walkman_headphones"]
var active_relic: String = ""            # Primary badge shown first, though all owned_relics passives apply!
var unlocked_blueprints: Dictionary = {
	"tube_cannon": true, "tp_sniper": true, "band_gatling": true, "box_shotgun": true,
	"mentos_fizz": true, "jawbreaker_slug": true, "rubber_swarm": true, "static_zapper": true,
	"none": true, "tape_wrap": true, "scope_tube": true, "fizz_tank": true, "walkman_amp": true
}

var car_radio_id: String = "surf_spy"    # "surf_spy", "skate_punk", "synth_cruise"
var dad_coffee_boost: bool = false
var has_wrist_charm: bool = false

# ---- CALIFORNIA JOURNEY STATE ----
var current_hub: String = "home"         # "home", "gas_station", "bixby", "diner", "redwood_outpost"
var current_room_title: String = "KID'S 90s BEDROOM — LOS ANGELES"
var current_leg_index: int = 0           # 0 = LA -> Morro Bay, 1 = Morro Bay -> Big Sur/Monterey, 2 = Golden Gate -> Redwoods Boss!
var selected_route_branch: String = "A"  # "A" (CA-1 Scenic Coast) or "B" (US-101 / Inland Cut-Off)
var total_miles_driven: int = 0
var run_kills: int = 0
var run_boss_defeated: bool = false

var finger_level: int = 1                # 1..3 Finger Gun tier
var has_ever_crafted: bool = false
var modal_open: bool = false

# Dad's Patience Timer (runs smoothly during exploration; pauses in modals!)
var patience_timer: float = 105.0
var patience_max: float = 105.0
var patience_stage: int = 1
var patience_paused: bool = false

# ---- DUAL CRAFTED 2x4 WEAPON SLOTS ----
# Slot 1 in highway is always Finger Guns; Slot 2 is crafted_weapon (equipped_weapons[0]); Slot 3 is secondary_weapon (equipped_weapons[1])!
var crafted_weapon: Dictionary = {}
var secondary_weapon: Dictionary = {}
var last_random_build_key: String = ""

const CURRENCIES := {
	"scrap": {"name": "2x4 SCRAP",  "icon": "SCRAP", "symbol": "🔧", "color": Color("#ffd23f")},
	"cash":  {"name": "ALLOWANCE",  "icon": "CASH",  "symbol": "$",  "color": Color("#52e068")}
}

# Legacy table kept for backwards-compat callers
const MATERIALS := {
	"scrap":     {"name": "2x4 SCRAP",  "icon": "SCRAP", "short": "🔧", "color": Color("#ffd23f")},
	"cash":      {"name": "ALLOWANCE",  "icon": "CASH",  "short": "$",  "color": Color("#52e068")},
	"tape":      {"name": "2x4 SCRAP",  "icon": "SCRAP", "short": "🔧", "color": Color("#ffd23f")},
	"cardboard": {"name": "2x4 SCRAP",  "icon": "SCRAP", "short": "🔧", "color": Color("#ffd23f")},
	"soda":      {"name": "2x4 SCRAP",  "icon": "SCRAP", "short": "🔧", "color": Color("#ffd23f")},
	"gizmo":     {"name": "2x4 SCRAP",  "icon": "SCRAP", "short": "🔧", "color": Color("#ffd23f")},
	"battery":   {"name": "2x4 SCRAP",  "icon": "SCRAP", "short": "🔧", "color": Color("#ffd23f")}
}

# ---- 30+ FLAVORFUL 1990s FOUND ITEMS -> CONSOLIDATE INTO SCRAP & CASH! ----
const LOOT_CATALOG := {
	"toy_chest_gizmos":   {"name": "Busted RC Car Motor & Lego Gears", "scrap": 4, "cash": 0, "grenade": 0, "tag": "BEDROOM STASH"},
	"desk_duct_tape":     {"name": "Half-Used Roll of Silver Duct Tape", "scrap": 3, "cash": 1, "grenade": 0, "tag": "DESK DRAWER"},
	"closet_fort_boxes":  {"name": "Corrugated Cardboard Fort Panels", "scrap": 3, "cash": 0, "grenade": 0, "tag": "FORT SUPPLY"},
	"piggy_quarters":     {"name": "Ceramic Dino Piggy-Bank Quarters", "scrap": 0, "cash": 4, "grenade": 0, "tag": "ALLOWANCE"},
	"kitchen_fridge_fizz":{"name": "Shaken 2-Liter Mountain Fizz & Cans", "scrap": 2, "cash": 1, "grenade": 1, "tag": "FRIDGE RAID"},
	"kitchen_pantry":     {"name": "Empty Cereal Boxes & Rubber Bands", "scrap": 3, "cash": 0, "grenade": 0, "tag": "PANTRY"},
	"kitchen_junk_drawer":{"name": "9V Battery, Twist-Ties & Superglue", "scrap": 4, "cash": 2, "grenade": 0, "tag": "JUNK DRAWER"},
	"couch_cushions":     {"name": "Sticky Couch Quarters & Dad's Keys!", "scrap": 1, "cash": 3, "grenade": 0, "tag": "LIVING ROOM", "event": "found_dad_keys"},
	"treehouse_cache":    {"name": "KND Sector Blueprint & PVC Elbows", "scrap": 5, "cash": 0, "grenade": 0, "tag": "TREEHOUSE HQ"},
	"sandbox_treasure":   {"name": "Buried Action Figure & Metal Washers", "scrap": 3, "cash": 1, "grenade": 0, "tag": "SANDBOX"},
	"suburban_mailbox":   {"name": "Free Sample Catalog & Rebate Dollar", "scrap": 2, "cash": 2, "grenade": 0, "tag": "MAILBOX"},
	"garage_toolchest":   {"name": "Dad's Hose Clamps & Electrical Tape", "scrap": 5, "cash": 0, "grenade": 0, "tag": "GARAGE"},
	"garage_soda_flat":   {"name": "Warm Garage Soda Six-Pack & CRV Cans", "scrap": 2, "cash": 2, "grenade": 1, "tag": "GARAGE"},
	"gas_dumpster":       {"name": "Discarded Fan-Belt & PVC Pipe Offcuts", "scrap": 5, "cash": 0, "grenade": 0, "tag": "MORRO BAY"},
	"gas_ice_chest":      {"name": "Frosty Fizz Bottle & Lost Quarters", "scrap": 2, "cash": 3, "grenade": 1, "tag": "ICE CHEST"},
	"gas_fuel_island":    {"name": "Squeegee Handle & Cardboard Oil Case", "scrap": 4, "cash": 1, "grenade": 0, "tag": "FUEL ISLAND"},
	"gas_mechanic_box":   {"name": " Lug-Nuts, Springs & Silver Tape", "scrap": 6, "cash": 0, "grenade": 0, "tag": "SERVICE BAY"},
	"mart_soda_cooler":   {"name": "CA-CRV Deposit Bottles & Cold Fizz", "scrap": 2, "cash": 3, "grenade": 1, "tag": "99c MART"},
	"mart_stock_boxes":   {"name": "Heavy-Duty Slushie Cup Shipping Boxes", "scrap": 4, "cash": 0, "grenade": 0, "tag": "STOCKROOM"},
	"mart_arcade_return": {"name": "Jammed Coin-Slot Quarters & Microswitch", "scrap": 3, "cash": 4, "grenade": 0, "tag": "ARCADE"},
	"bixby_driftwood":    {"name": "Big Sur Driftwood & Bridge Rivet Bolt", "scrap": 5, "cash": 2, "grenade": 0, "tag": "BIXBY BRIDGE"},
	"bixby_tourist_bin":  {"name": "Tourist Film Canisters & Binocular Lens", "scrap": 5, "cash": 3, "grenade": 0, "tag": "SCENIC VISTA"},
	"diner_soda_kegs":    {"name": "Pressurized Stainless Syrup Cylinder", "scrap": 5, "cash": 1, "grenade": 1, "tag": "MONTEREY"},
	"diner_patio_crate":  {"name": "Waxed Fry Cartons & Umbrella Clamp", "scrap": 4, "cash": 2, "grenade": 0, "tag": "BOARDWALK"},
	"diner_patio_tape":   {"name": "Boardwalk Carpenter's Gaffer Tape", "scrap": 5, "cash": 0, "grenade": 0, "tag": "BOARDWALK"},
	"diner_fizz_fountain":{"name": "High-Fizz Cherry Carbonator Valve", "scrap": 4, "cash": 2, "grenade": 1, "tag": "CHROME DINER"},
	"diner_jukebox_stash":{"name": "Wurlitzer Vacuum Tube & Silver Quarters", "scrap": 4, "cash": 5, "grenade": 0, "tag": "JUKEBOX"},
	"diner_takeout_stack":{"name": "Foil Burger Wrappers & Carry-Out Trays", "scrap": 4, "cash": 1, "grenade": 0, "tag": "TAKEOUT"},
	"redwood_logging_box":{"name": "Humboldt Pulley Gear & Pine-Sap Pitch", "scrap": 7, "cash": 0, "grenade": 1, "tag": "REDWOODS"},
	"redwood_curio_bin":  {"name": "Bigfoot Souvenir Pennies & Brass Spring", "scrap": 5, "cash": 5, "grenade": 0, "tag": "MYSTERY SHACK"}
}

# ---- 6x6x6 MODULAR 2x4 ARMORY PARTS (COST IN PURE 🔧 SCRAP!) ----
const CHASSIS := {
	"tube_cannon": {
		"name": "2-LITER FIZZ BAZOOKA", "noun": "BAZOOKA", "archetype": "SPLASH MORTAR",
		"dmg": 36, "rate": 0.40, "clip": 7, "dur": 4, "splash": 48.0, "pellets": 1, "crit_bonus": 1.85,
		"cost_scrap": 6, "sprite_key": "wep_soda", "color": Color("#52e068"),
		"desc": "Taped 2-liter pressure tube that lobs explosive fizzy shells."
	},
	"tp_sniper": {
		"name": "TP-ROLL RAIL SNIPER", "noun": "RAILGUN", "archetype": "PRECISION CRIT",
		"dmg": 56, "rate": 0.54, "clip": 5, "dur": 3, "splash": 14.0, "pellets": 1, "crit_bonus": 2.35,
		"cost_scrap": 7, "sprite_key": "wep_sniper", "color": Color("#ffd23f"),
		"desc": "Triple-extended paper-towel barrel with massive 2.35x turret crits."
	},
	"band_gatling": {
		"name": "RUBBER-BAND GATLING", "noun": "GATLING", "archetype": "RAPID ROTARY",
		"dmg": 14, "rate": 0.10, "clip": 26, "dur": 4, "splash": 10.0, "pellets": 1, "crit_bonus": 1.65,
		"cost_scrap": 8, "sprite_key": "wep_gatling", "color": Color("#ff9f1c"),
		"desc": "Hand-cranked pencil-spool minigun that hoses down lanes."
	},
	"box_shotgun": {
		"name": "CEREAL-BOX SCATTERGUN", "noun": "BLUNDERBUSS", "archetype": "FLAK SPREAD",
		"dmg": 44, "rate": 0.45, "clip": 6, "dur": 4, "splash": 34.0, "pellets": 4, "crit_bonus": 1.70,
		"cost_scrap": 7, "sprite_key": "wep_shield", "color": Color("#e76f51"),
		"desc": "Wide cardboard funnel blasting a 4-pellet wall that shreds rockets."
	},
	"soaker_lance": {
		"name": "HYDRO-SOAKER LANCE", "noun": "SOAKER", "archetype": "PRESSURE STREAM",
		"dmg": 22, "rate": 0.15, "clip": 18, "dur": 5, "splash": 24.0, "pellets": 1, "crit_bonus": 1.80,
		"cost_scrap": 9, "sprite_key": "wep_soaker", "color": Color("#4cc9f0"),
		"desc": "High-pressure coastal water-cannon stream with zero recoil."
	},
	"roman_launcher": {
		"name": "PVC ROMAN-CANDLE POD", "noun": "FIREWORK POD", "archetype": "3-BURST VOLLEY",
		"dmg": 48, "rate": 0.48, "clip": 6, "dur": 5, "splash": 56.0, "pellets": 3, "crit_bonus": 1.90,
		"cost_scrap": 11, "sprite_key": "wep_roman", "color": Color("#ff477e"),
		"desc": "3-tube PVC firework rack firing dazzling multi-color star bursts!"
	}
}

const PAYLOADS := {
	"mentos_fizz": {
		"name": "MENTOS FIZZ CORE", "adj": "FIZZY",
		"dmg_mult": 1.18, "rate_mult": 1.00, "splash_add": 22.0, "armor_pierce": 0.80,
		"cost_scrap": 4, "proj_color": Color("#52e068"),
		"desc": "+18% damage & foaming green carbonation splash cloud."
	},
	"jawbreaker_slug": {
		"name": "JAWBREAKER SLUG", "adj": "CRUSHER",
		"dmg_mult": 1.34, "rate_mult": 1.06, "splash_add": 4.0, "armor_pierce": 1.05,
		"cost_scrap": 5, "proj_color": Color("#ff595e"),
		"desc": "+34% heavy candy impact that punches straight through Semi armor!"
	},
	"rubber_swarm": {
		"name": "SUPER-BALL SWARM", "adj": "BOUNCY",
		"dmg_mult": 0.96, "rate_mult": 0.76, "splash_add": 12.0, "armor_pierce": 0.75,
		"cost_scrap": 4, "proj_color": Color("#ffd23f"),
		"desc": "+24% faster fire rate & wide projectile-intercept hitbox."
	},
	"static_zapper": {
		"name": "9V STATIC ZAPPER", "adj": "SHOCK",
		"dmg_mult": 1.20, "rate_mult": 0.94, "splash_add": 18.0, "armor_pierce": 0.95,
		"cost_scrap": 6, "proj_color": Color("#4cc9f0"),
		"desc": "Arcing 9V shock bolts that stun turrets & break enemy Big-Hit charges!"
	},
	"hot_sauce": {
		"name": "CHILI HOT-SAUCE", "adj": "SCORCHING",
		"dmg_mult": 1.28, "rate_mult": 0.96, "splash_add": 26.0, "armor_pierce": 0.90,
		"cost_scrap": 6, "proj_color": Color("#ff7b00"),
		"desc": "+28% spicy sizzle damage & fiery salsa splash!"
	},
	"pop_rocks": {
		"name": "POP-ROCKS CLUSTER", "adj": "CRACKLING",
		"dmg_mult": 1.38, "rate_mult": 0.98, "splash_add": 36.0, "armor_pierce": 0.95,
		"cost_scrap": 8, "proj_color": Color("#ff66d8"),
		"desc": "+38% damage & crackling secondary candy explosions on every hit!"
	}
}

const GADGETS := {
	"none": {
		"name": "STRIPPED-DOWN", "prefix": "",
		"dmg_mult": 1.00, "rate_mult": 1.00, "dur_add": 0, "clip_mult": 1.0,
		"cost_scrap": 0, "color": Color("#9e9486"),
		"desc": "No extra attachment — light & cheap!"
	},
	"tape_wrap": {
		"name": "SILVER TAPE ARMOR", "prefix": "ARMORED",
		"dmg_mult": 1.04, "rate_mult": 1.00, "dur_add": 2, "clip_mult": 1.15,
		"cost_scrap": 4, "color": Color("#cfd8df"),
		"desc": "+2 Silver Gun-Tape Shields & +15% magazine size."
	},
	"scope_tube": {
		"name": "MAGNIFIER CRIT SCOPE", "prefix": "SNIPER",
		"dmg_mult": 1.20, "rate_mult": 1.00, "dur_add": 0, "clip_mult": 1.0,
		"cost_scrap": 5, "color": Color("#4cc9f0"),
		"desc": "+20% crit/direct firepower & pinpoint barrel alignment."
	},
	"fizz_tank": {
		"name": "UNDERBARREL 2L TANK", "prefix": "PRESSURIZED",
		"dmg_mult": 1.15, "rate_mult": 0.95, "dur_add": 1, "clip_mult": 1.25,
		"cost_scrap": 5, "color": Color("#52e068"),
		"desc": "+15% damage, +25% clip & +1 Gun-Tape Shield."
	},
	"walkman_amp": {
		"name": "WALKMAN BASS BOOSTER", "prefix": "OVERDRIVE",
		"dmg_mult": 1.10, "rate_mult": 0.84, "dur_add": 1, "clip_mult": 1.10,
		"cost_scrap": 6, "color": Color("#9b5de5"),
		"desc": "+16% faster firing cadence & +1 Gun-Tape Shield!"
	},
	"alarm_bell": {
		"name": "ALARM-CLOCK AUTOLOADER", "prefix": "TURBO",
		"dmg_mult": 1.16, "rate_mult": 0.88, "dur_add": 2, "clip_mult": 1.40,
		"cost_scrap": 7, "color": Color("#ffd23f"),
		"desc": "+40% huge clip, +12% fire rate & +2 Gun-Tape Shields!"
	}
}

const THROWABLES := {
	"fizz_bomb": {
		"name": "2-LITER FIZZ BOMB", "short": "FIZZ BOMB",
		"dmg": 145.0, "radius": 230.0, "color": Color("#52e068"), "craft_scrap": 3,
		"desc": "Shaken 2-liter Mentos bomb — massive green blast & clears incoming rockets!"
	},
	"water_cluster": {
		"name": "WATER-BALLOON CLUSTER", "short": "3x BALLOONS",
		"dmg": 95.0, "radius": 310.0, "color": Color("#4cc9f0"), "craft_scrap": 3,
		"desc": "Tosses 3 splashing balloons across wide highway lanes at once!"
	},
	"stink_pinecone": {
		"name": "PINECONE STINK-BOMB", "short": "STINK CONE",
		"dmg": 115.0, "radius": 250.0, "color": Color("#c9e265"), "craft_scrap": 4,
		"desc": "Humboldt sap-cloud jams enemy turrets for 4.5s & melts armor!"
	}
}

const RELICS := {
	"pog_slammer": {
		"name": "SHARK POG SLAMMER", "icon": "POG", "color": Color("#ffd23f"),
		"desc": "Heavy brass slammer: +25% Weak-Spot Crit Damage on all weapons!"
	},
	"walkman_headphones": {
		"name": "FOAM-EAR WALKMAN", "icon": "TAPE", "color": Color("#9b5de5"),
		"desc": "Non-stop 90s mixtape: Hype decays 40% slower & every leg starts HYPED!"
	},
	"wrist_slingshot": {
		"name": "VELCRO WRIST-BRACE", "icon": "BRACE", "color": Color("#ff595e"),
		"desc": "Finger-Gun Right-Click AOE charges 35% faster & deals +20% blast!"
	},
	"spy_periscope": {
		"name": "CEREAL-BOX PERISCOPE", "icon": "SCOPE", "color": Color("#4cc9f0"),
		"desc": "Eagle eye: Roadside landmarks & enemy wrecks drop +40% bonus Scrap & $!"
	},
	"mood_ring": {
		"name": "COLOR-SHIFT MOOD RING", "icon": "RING", "color": Color("#2ec4b6"),
		"desc": "90s gift-shop magic: Every crafted 2x4 gun gets +1 extra Gun-Tape Shield!"
	},
	"dino_tamagotchi": {
		"name": "CYBER-DINO KEYCHAIN", "icon": "PET", "color": Color("#52e068"),
		"desc": "Beeps happily & auto-repairs +1 Gun-Tape Shield every 18s on the road!"
	},
	"lucky_skate_wheel": {
		"name": "URETHANE SKATE WHEEL", "icon": "WHEEL", "color": Color("#ff9f1c"),
		"desc": "+18% Walk Speed at stops & +1 Max Heart (heals +1 Heart immediately)!"
	},
	"road_atlas": {
		"name": "RAND McNALLY ATLAS", "icon": "MAP", "color": Color("#3a86ff"),
		"desc": "Dad's highlighted map: +15s Dad Patience at stops & -$1 Shop discount!"
	}
}

const CAR_RADIOS := {
	"surf_spy":     {"name": "99.1 SURF-SPY FM",   "desc": "+15% Weak-Spot Crit Damage", "color": Color("#4cc9f0")},
	"skate_punk":   {"name": "K-RAD SKATE TAPE",   "desc": "+15% Weapon Fire Rate",      "color": Color("#ff595e")},
	"synth_cruise": {"name": "COASTAL SYNTH MIX",  "desc": "+30% Hype Streak Gain",      "color": Color("#9b5de5")}
}

# ---- AUTHENTIC CALIFORNIA COAST ROAD-TRIP LEGS & BRANCHES ----
const CALIFORNIA_LEGS := [
	{
		"index": 0,
		"title": "LEG 1: LOS ANGELES -> MORRO BAY",
		"miles_start": 0,
		"miles_end": 195,
		"next_hub": "gas_station",
		"next_room": "gas_station_lot",
		"landmarks": ["LOS ANGELES", "SANTA MONICA PIER", "MALIBU BLUFFS", "SANTA BARBARA", "MORRO ROCK"],
		"branch_A": {
			"code": "CA-1 NORTH",
			"name": "PACIFIC COAST HWY (SANTA MONICA & MALIBU)",
			"desc": "Sweeping ocean cliff turns, surf shacks, palm beaches & coastal patrol cars.",
			"bonus": "+$4 Bonus Cash from Beach Billboards",
			"curve_mult": 1.15, "theme": "malibu_coast"
		},
		"branch_B": {
			"code": "US-101 CUT-OFF",
			"name": "VASQUEZ ROCKS & CANYON EXPRESS",
			"desc": "Dramatic desert-canyon S-curves, roadside taco turrets & armored scrap semis.",
			"bonus": "+35% Bonus 2x4 Scrap from Heavy Convoys",
			"curve_mult": 0.95, "theme": "mojave_canyon"
		}
	},
	{
		"index": 1,
		"title": "LEG 2: MORRO BAY -> BIG SUR & MONTEREY",
		"miles_start": 195,
		"miles_end": 345,
		"next_hub": "diner",
		"next_room": "diner_lot",
		"landmarks": ["MORRO BAY", "RAGGED POINT", "BIG SUR CLIFFS", "BIXBY CREEK BRIDGE", "MONTEREY BAY"],
		"branch_A": {
			"code": "CA-1 CLIFFS",
			"name": "BIG SUR HAIRPINS & BIXBY CREEK BRIDGE",
			"desc": "Sheer Pacific cliff curves across the iconic white arches of Bixby Creek Bridge!",
			"bonus": "Unlocks Hydro-Soaker Blueprint + Bonus Relic Roll",
			"curve_mult": 1.35, "theme": "big_sur_bixby"
		},
		"branch_B": {
			"code": "HWY 101 / 17",
			"name": "SALINAS FRUIT STANDS & SANTA CRUZ STRIP",
			"desc": "Rolling golden hills, shootable artichoke/berry stands & boardwalk traffic.",
			"bonus": "+$6 Bonus Allowance from Roadside Stands",
			"curve_mult": 1.05, "theme": "santa_cruz"
		}
	},
	{
		"index": 2,
		"title": "LEG 3: GOLDEN GATE BRIDGE -> AVENUE OF THE GIANTS (FINAL BOSS!)",
		"miles_start": 345,
		"miles_end": 615,
		"next_hub": "home",
		"next_room": "kid_bedroom",
		"landmarks": ["SAN FRANCISCO", "GOLDEN GATE BRIDGE", "MARIN HEADLANDS", "DRIVE-THRU REDWOOD", "AVENUE OF THE GIANTS"],
		"branch_A": {
			"code": "US-101 GOLDEN GATE",
			"name": "GOLDEN GATE BRIDGE -> HUMBOLDT REDWOODS",
			"desc": "Race through the orange towers of the Golden Gate Bridge into 300-ft Redwoods & face GOLIATH MK-IV!",
			"bonus": "+1 Free Throwable Refill Entering Boss Fight",
			"curve_mult": 1.25, "theme": "golden_gate_redwoods"
		},
		"branch_B": {
			"code": "CA-1 LOST COAST",
			"name": "MISTY LOST COAST -> CHANDELIER TREE GROVE",
			"desc": "Wild sea-stack hairpins plunging into ancient mossy Redwood tunnels & GOLIATH MK-IV!",
			"bonus": "+2 Bonus Gun-Tape Armor on All Equipped Guns",
			"curve_mult": 1.40, "theme": "golden_gate_redwoods"
		}
	}
]

func _ready() -> void:
	_sync_legacy_inventory()
	reset_hub_timer("home")

func _process(delta: float) -> void:
	if modal_open or patience_paused:
		return
	patience_timer = maxf(0.0, patience_timer - delta)
	var pct := patience_timer / maxf(1.0, patience_max)
	var new_stage := 1
	if pct <= 0.18:
		new_stage = 3
	elif pct <= 0.45:
		new_stage = 2
	if new_stage != patience_stage:
		patience_stage = new_stage
		patience_stage_changed.emit(patience_stage)
		if AudioSynth:
			AudioSynth.play_horn(patience_stage == 3)

func _sync_legacy_inventory() -> void:
	inventory["scrap"] = scrap
	inventory["cash"] = cash
	inventory["tape"] = scrap
	inventory["cardboard"] = scrap
	inventory["soda"] = scrap
	inventory["gizmo"] = scrap
	inventory["battery"] = scrap

func has_relic(relic_id: String) -> bool:
	return owned_relics.has(relic_id)

func grant_relic(relic_id: String) -> bool:
	if not RELICS.has(relic_id) or owned_relics.has(relic_id):
		return false
	owned_relics.append(relic_id)
	if active_relic == "":
		active_relic = relic_id
	if relic_id == "lucky_skate_wheel":
		max_hearts = 6
		hearts = mini(max_hearts, hearts + 1)
	if relic_id == "wrist_slingshot":
		has_wrist_charm = true
	if relic_id == "road_atlas":
		patience_max += 15.0
		patience_timer = minf(patience_max, patience_timer + 15.0)
	relic_changed.emit()
	stats_changed.emit()
	var r: Dictionary = RELICS[relic_id]
	toast_requested.emit("RELIC EQUIPPED: %s!" % r["name"], r["color"])
	return true

func unlock_leg_rewards(cleared_leg: int) -> Array[String]:
	var newly_unlocked: Array[String] = []
	var candidates: Array[String] = []
	if cleared_leg == 0:
		candidates = ["soaker_lance", "hot_sauce", "alarm_bell"]
	elif cleared_leg >= 1:
		candidates = ["roman_launcher", "pop_rocks", "soaker_lance", "hot_sauce", "alarm_bell"]
	for pid in candidates:
		if not unlocked_blueprints.has(pid):
			unlocked_blueprints[pid] = true
			newly_unlocked.append(pid)
	return newly_unlocked

func is_part_unlocked(part_id: String) -> bool:
	return unlocked_blueprints.get(part_id, false)

func reset_hub_timer(hub_id: String) -> void:
	current_hub = hub_id
	patience_paused = false
	var bonus := 15.0 if has_relic("road_atlas") else 0.0
	patience_max = (105.0 if hub_id == "home" else 85.0) + bonus
	patience_timer = patience_max
	patience_stage = 1
	stats_changed.emit()

func reset_run() -> void:
	max_hearts = 5
	hearts = 5
	grenades = 2
	max_grenades = 5
	throwable_type = "fizz_bomb"
	scrap = 4
	cash = 5
	has_wrist_charm = false
	dad_coffee_boost = false
	car_radio_id = "surf_spy"
	current_leg_index = 0
	selected_route_branch = "A"
	total_miles_driven = 0
	run_kills = 0
	run_boss_defeated = false
	finger_level = 1
	has_ever_crafted = false
	crafted_weapon = {}
	secondary_weapon = {}
	last_random_build_key = ""
	owned_relics.clear()
	active_relic = ""
	searched_containers.clear()
	vendor_stock.clear()
	completed_events.clear()
	unlocked_blueprints = {
		"tube_cannon": true, "tp_sniper": true, "band_gatling": true, "box_shotgun": true,
		"mentos_fizz": true, "jawbreaker_slug": true, "rubber_swarm": true, "static_zapper": true,
		"none": true, "tape_wrap": true, "scope_tube": true, "fizz_tank": true, "walkman_amp": true
	}
	_sync_legacy_inventory()
	reset_hub_timer("home")
	inventory_changed.emit()
	stats_changed.emit()

func set_modal_open(open: bool) -> void:
	modal_open = open
	modal_state_changed.emit(open)

func add_scrap(amount: int, reason: String = "", silent: bool = false) -> void:
	if amount <= 0:
		return
	scrap += amount
	_sync_legacy_inventory()
	inventory_changed.emit()
	if not silent:
		var msg := "+%d SCRAP" % amount if reason == "" else "%s (+%d SCRAP)" % [reason, amount]
		toast_requested.emit(msg, Color("#ffd23f"))

func add_cash(amount: int, reason: String = "", silent: bool = false) -> void:
	if amount <= 0:
		return
	cash += amount
	_sync_legacy_inventory()
	inventory_changed.emit()
	if not silent:
		var msg := "+$%d ALLOWANCE" % amount if reason == "" else "%s (+$%d)" % [reason, amount]
		toast_requested.emit(msg, Color("#52e068"))

# Collects a named 1990s object and consolidates it into SCRAP, CASH, and/or THROWABLES!
func collect_loot_item(loot_id: String, fallback_scrap: int = 3) -> Dictionary:
	var entry: Dictionary = LOOT_CATALOG.get(loot_id, {
		"name": "Assorted 90s Tinkering Junk",
		"scrap": fallback_scrap,
		"cash": 0,
		"grenade": 0,
		"tag": "SCAVENGED"
	}).duplicate()

	var s_gain := int(entry.get("scrap", 0))
	var c_gain := int(entry.get("cash", 0))
	var g_gain := int(entry.get("grenade", 0))
	if has_relic("spy_periscope") and s_gain > 0:
		s_gain += 1

	if s_gain > 0:
		scrap += s_gain
	if c_gain > 0:
		cash += c_gain
	if g_gain > 0:
		grenades = mini(max_grenades, grenades + g_gain)
	if entry.has("event"):
		completed_events[str(entry["event"])] = true

	entry["scrap_gained"] = s_gain
	entry["cash_gained"] = c_gain
	entry["grenade_gained"] = g_gain

	_sync_legacy_inventory()
	inventory_changed.emit()
	stats_changed.emit()
	loot_card_requested.emit(entry)

	var summary_parts: PackedStringArray = []
	if s_gain > 0:
		summary_parts.append("+%d SCRAP" % s_gain)
	if c_gain > 0:
		summary_parts.append("+$%d" % c_gain)
	if g_gain > 0:
		summary_parts.append("+%d BOMB" % g_gain)
	toast_requested.emit("%s (%s)" % [entry["name"], ", ".join(summary_parts)], Color("#ffd23f"))
	return entry

# Legacy bridge: automatically converts old 5-material pickups into consolidated 2-currency gains!
func add_material(mat_id: String, qty: int = 1) -> void:
	if mat_id == "cash":
		add_cash(qty)
		return
	var mult := 2 if (mat_id == "tape" or mat_id == "cardboard" or mat_id == "soda") else (3 if mat_id == "gizmo" else (4 if mat_id == "battery" else 1))
	add_scrap(maxi(1, qty * mult))

func can_afford_scrap(cost_scrap: int) -> bool:
	return scrap >= cost_scrap

func spend_scrap(cost_scrap: int) -> bool:
	if scrap < cost_scrap:
		return false
	scrap -= cost_scrap
	_sync_legacy_inventory()
	inventory_changed.emit()
	return true

func can_afford_cash(cost_cash: int) -> bool:
	return cash >= cost_cash

func spend_cash(cost_cash: int) -> bool:
	if cash < cost_cash:
		return false
	cash -= cost_cash
	_sync_legacy_inventory()
	inventory_changed.emit()
	return true

# Unified cost dictionary check: supports {"scrap": X, "cash": Y} (and legacy material keys)
func _normalize_cost(cost: Dictionary) -> Dictionary:
	var need_scrap := 0
	var need_cash := 0
	for k in cost.keys():
		var v := int(cost[k])
		if k == "cash":
			need_cash += v
		elif k == "scrap":
			need_scrap += v
		else:
			need_scrap += v * 2
	return {"scrap": need_scrap, "cash": need_cash}

func can_afford(cost: Dictionary) -> bool:
	var norm := _normalize_cost(cost)
	return scrap >= int(norm["scrap"]) and cash >= int(norm["cash"])

func spend(cost: Dictionary) -> bool:
	var norm := _normalize_cost(cost)
	if scrap < int(norm["scrap"]) or cash < int(norm["cash"]):
		return false
	scrap -= int(norm["scrap"])
	cash -= int(norm["cash"])
	_sync_legacy_inventory()
	inventory_changed.emit()
	return true

func mark_searched(container_id: String) -> void:
	searched_containers[container_id] = true

func is_searched(container_id: String) -> bool:
	return searched_containers.has(container_id)

func assemble_weapon(c_id: String, p_id: String, g_id: String) -> Dictionary:
	var c: Dictionary = CHASSIS.get(c_id, CHASSIS["tube_cannon"])
	var p: Dictionary = PAYLOADS.get(p_id, PAYLOADS["mentos_fizz"])
	var g: Dictionary = GADGETS.get(g_id, GADGETS["none"])
	var prefix: String = g["prefix"]
	var full_name := ("%s %s %s" % [prefix, p["adj"], c["noun"]]).strip_edges()

	var dmg := roundi(clampf(float(c["dmg"]) * float(p["dmg_mult"]) * float(g["dmg_mult"]), 6.0, 165.0))
	var rate := snappedf(clampf(float(c["rate"]) * float(p["rate_mult"]) * float(g["rate_mult"]), 0.07, 0.85), 0.01)
	var clip := maxi(3, roundi(float(c["clip"]) * float(g["clip_mult"])))
	var relic_tape := 1 if has_relic("mood_ring") else 0
	var dur := mini(9, int(c["dur"]) + int(g["dur_add"]) + relic_tape)
	var splash := float(c["splash"]) + float(p["splash_add"])
	var total_scrap := int(c["cost_scrap"]) + int(p["cost_scrap"]) + int(g["cost_scrap"])
	var recipe := {"scrap": total_scrap}

	return {
		"build_key": "%s|%s|%s" % [c_id, p_id, g_id],
		"chassis_id": c_id,
		"payload_id": p_id,
		"gadget_id": g_id,
		"name": full_name,
		"archetype": str(c["archetype"]),
		"sprite_key": str(c["sprite_key"]),
		"damage": dmg,
		"fire_rate": rate,
		"clip_size": clip,
		"splash": splash,
		"pellets": int(c["pellets"]),
		"crit_bonus": float(c["crit_bonus"]),
		"armor_pierce": float(p["armor_pierce"]),
		"proj_color": p["proj_color"],
		"accent_color": c["color"],
		"durability": dur,
		"max_durability": dur,
		"cost_scrap": total_scrap,
		"recipe": recipe
	}

func equip_crafted_weapon(weapon: Dictionary, slot_index: int = 0) -> void:
	if slot_index <= 0 or crafted_weapon.is_empty():
		crafted_weapon = weapon.duplicate(true)
	else:
		secondary_weapon = weapon.duplicate(true)
	has_ever_crafted = true
	stats_changed.emit()

func roll_random_affordable_build() -> Dictionary:
	var pool: Array = []
	for c_id in CHASSIS.keys():
		if not is_part_unlocked(str(c_id)):
			continue
		for p_id in PAYLOADS.keys():
			if not is_part_unlocked(str(p_id)):
				continue
			for g_id in GADGETS.keys():
				if not is_part_unlocked(str(g_id)):
					continue
				var w := assemble_weapon(str(c_id), str(p_id), str(g_id))
				if scrap >= int(w["cost_scrap"]):
					var weight := 10 if str(g_id) != "none" else 2
					for _i in range(weight):
						pool.append(w)
	if pool.is_empty():
		return {}
	var filtered: Array = pool.filter(func(x): return x["build_key"] != last_random_build_key)
	var pick_from := filtered if not filtered.is_empty() else pool
	var chosen: Dictionary = pick_from[randi() % pick_from.size()]
	last_random_build_key = chosen["build_key"]
	return chosen

func get_vendor_offers(vendor_id: String) -> Array:
	var disc := 1 if has_relic("road_atlas") else 0
	var defs: Array = []
	if vendor_id == "rick":
		defs = [
			{"id": "rick_slush",   "name": "99c NEON SLUSHIE",       "desc": "Brain-freeze heal: Restores +2 Hearts!", "cost": {"cash": maxi(1, 2 - disc)}, "stock": 3, "kind": "heal", "qty": 2},
			{"id": "rick_scrap",   "name": "MECHANIC SCRAP BUCKET",  "desc": "Duct tape, PVC & clamps: +7 2x4 SCRAP!", "cost": {"cash": maxi(1, 3 - disc)}, "stock": 3, "kind": "scrap", "qty": 7},
			{"id": "rick_grenade", "name": "6-PACK MOUNTAIN FIZZ",   "desc": "Packs +2 Homemade Throwables!", "cost": {"cash": maxi(1, 3 - disc)}, "stock": 2, "kind": "grenade", "qty": 2},
			{"id": "rick_relic",   "name": "CYBER-DINO KEYCHAIN",    "desc": "90s Counter Relic: Auto-repairs Gun Tape every 18s!", "cost": {"cash": maxi(2, 6 - disc)}, "stock": 1, "kind": "relic", "relic_id": "dino_tamagotchi"},
			{"id": "rick_tape_in", "name": "BOTTLE DEPOSIT RETURN",  "desc": "Trade 3 Scrap of empty cans for +$3 Cash!", "cost": {"scrap": 3}, "stock": 2, "kind": "cash", "qty": 3}
		]
	elif vendor_id == "flo":
		defs = [
			{"id": "flo_shake",    "name": "MONTEREY CHERRY SHAKE",  "desc": "Thick malt float: Restores +2 Hearts!", "cost": {"cash": maxi(1, 2 - disc)}, "stock": 3, "kind": "heal", "qty": 2},
			{"id": "flo_special",  "name": "CHROME STAR BURGER BOX", "desc": "Full heal (5/5 Hearts) + +1 Throwable!", "cost": {"cash": maxi(2, 5 - disc)}, "stock": 1, "kind": "full_meal", "qty": 5},
			{"id": "flo_coffee",   "name": "DAD'S DOUBLE ESPRESSO",  "desc": "Caffeinated Dad weaves faster: -20% enemy accuracy & +2 Tape!", "cost": {"cash": maxi(2, 4 - disc)}, "stock": 1, "kind": "dad_coffee", "qty": 1},
			{"id": "flo_scrap",    "name": "BOARDWALK HARDWARE TIN", "desc": "Heavy coastal bolts & springs: +9 2x4 SCRAP!", "cost": {"cash": maxi(2, 4 - disc)}, "stock": 3, "kind": "scrap", "qty": 9},
			{"id": "flo_relic",    "name": "COLOR-SHIFT MOOD RING",  "desc": "Diner Counter Relic: +1 extra Gun-Tape Shield on all guns!", "cost": {"cash": maxi(2, 6 - disc)}, "stock": 1, "kind": "relic", "relic_id": "mood_ring"}
		]
	elif vendor_id == "ranger":
		defs = [
			{"id": "rng_cider",    "name": "HUMBOLDT APPLE CIDER",   "desc": "Warm redwood mug: Restores +3 Hearts!", "cost": {"cash": maxi(1, 3 - disc)}, "stock": 2, "kind": "heal", "qty": 3},
			{"id": "rng_scrap",    "name": "LOGGING-CAMP GEAR CRATE","desc": "Heavy chains & pulleys: +11 2x4 SCRAP!", "cost": {"cash": maxi(2, 4 - disc)}, "stock": 2, "kind": "scrap", "qty": 11},
			{"id": "rng_bombs",    "name": "PINE-SAP BOMB BUNDLE",   "desc": "Fills Throwable Pouch to MAX!", "cost": {"cash": maxi(2, 4 - disc)}, "stock": 2, "kind": "grenade", "qty": 5}
		]
	for d in defs:
		if not vendor_stock.has(d["id"]):
			vendor_stock[d["id"]] = int(d["stock"])
		d["remaining"] = int(vendor_stock[d["id"]])
	return defs

func buy_vendor_offer(offer: Dictionary) -> bool:
	var oid: String = offer["id"]
	if int(vendor_stock.get(oid, 0)) <= 0:
		return false
	var kind: String = str(offer["kind"])
	if kind == "heal" and hearts >= max_hearts:
		toast_requested.emit("HEARTS ALREADY FULL!", Color("#ffd23f"))
		return false
	if kind == "grenade" and grenades >= max_grenades:
		toast_requested.emit("THROWABLE POUCH FULL!", Color("#ffd23f"))
		return false
	if kind == "relic" and has_relic(str(offer.get("relic_id", ""))):
		toast_requested.emit("ALREADY OWN THIS RELIC!", Color("#ffd23f"))
		return false
	if not spend(offer["cost"]):
		toast_requested.emit("NOT ENOUGH ALLOWANCE / SCRAP!", Color("#ff595e"))
		return false

	vendor_stock[oid] = int(vendor_stock[oid]) - 1
	match kind:
		"scrap":
			add_scrap(int(offer["qty"]), offer["name"])
		"cash":
			add_cash(int(offer["qty"]), offer["name"])
		"heal":
			hearts = mini(max_hearts, hearts + int(offer["qty"]))
			stats_changed.emit()
			toast_requested.emit("+%d HEARTS RESTORED!" % int(offer["qty"]), Color("#ff595e"))
		"full_meal":
			hearts = max_hearts
			grenades = mini(max_grenades, grenades + 1)
			stats_changed.emit()
			toast_requested.emit("FULL HEARTS +1 THROWABLE!", Color("#52e068"))
		"grenade":
			grenades = mini(max_grenades, grenades + int(offer["qty"]))
			stats_changed.emit()
			toast_requested.emit("+%d THROWABLES PACKED!" % int(offer["qty"]), Color("#ff9f1c"))
		"relic":
			grant_relic(str(offer["relic_id"]))
		"dad_coffee":
			dad_coffee_boost = true
			if not crafted_weapon.is_empty():
				crafted_weapon["durability"] = mini(9, int(crafted_weapon["durability"]) + 2)
				crafted_weapon["max_durability"] = maxi(int(crafted_weapon["max_durability"]), int(crafted_weapon["durability"]))
			stats_changed.emit()
			toast_requested.emit("DAD CAFFEINATED! +EVASION & +2 GUN TAPE!", Color("#ffd23f"))
	if AudioSynth:
		AudioSynth.play_craft()
	return true
