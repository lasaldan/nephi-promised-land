extends ShipChapter

# Late on the first day at sea, on the ShipAtSea Set. Nephi finds Sam still at
# the helm and tells him he has done well. The sun goes down, and Sam asks
# him to light the three lamps on the upper deck. Nephi takes his fire stones
# from the honey crate in the hold, goes up and strikes a light at each lamp
# (each a ShipLantern under Ship/Decks/Upper), then sets them back on the crate,
# beside Lehi's bunk. Lehi calls everyone up,
# and the whole family gathers at the bow, Nephi too, where Lehi speaks to
# them and asks Sam to pray. Their arms folded, it fades out into the night.

# The afternoon this opens on, and the evening it has become by the time the
# lamps are lit (hours, DayNight). The sun starts going down as Nephi speaks
# to Sam and never stops the action: it warms while they talk, then deepens
# slowly while he lights the lamps. AFTERNOON is the last of the white day
# light (DayNight's day key ends at 17.5), so the change shows at once.
const AFTERNOON := 17.5
const EVENING := 20.25
const EVENING_SECONDS := 86.0

# How near the fire stones' crate Nephi must come to set them back, in tiles.
const STONES_REACH := 0.9
# Seconds he takes to set them down: one work cycle.
const SET_DOWN_SECONDS := 0.8

# Nephi beside Sam at the helm (the Ship's pixels), as ship_at_sea left them.
const NEPHI_START := Vector2(530, 134)
const HELM_SPOT := Vector2(520, 96)

# Everyone as the afternoon finds them, as in ship_at_sea: Sam at the helm,
# a few on deck, most below, some awake on a bunk's edge or the floor, some
# asleep, Sariah lying awake, the boys running about the hold.
func afternoon() -> Dictionary:
	return {
		"sam": {"deck": UPPER, "at": HELM_SPOT, "facing": "left", "habit": Tend.new("left")},
		"zoram": {"deck": UPPER, "at": Vector2(232, 68), "facing": "right", "habit": Meander.new(1.5)},
		"ishmael_son_1": {"deck": UPPER, "at": Vector2(264, 68), "facing": "left", "habit": Meander.new(1.5)},
		"laman": {"deck": UPPER, "at": Vector2(184, 204), "facing": "down", "habit": Meander.new(1.5)},
		"lemuel": {"deck": UPPER, "at": Vector2(216, 204), "facing": "down", "habit": Meander.new(1.5)},
		"sister_1": {"deck": UPPER, "at": Vector2(-16, 106), "facing": "left"},
		"lehi": {"bunk_edge": "BunkNorth1"},
		"ishmael_wife": {"bed": "BunkNorth1", "berth": BunkBed.TOP},
		"ishmael_daughter_5": {"bunk_edge": "BunkNorth3"},
		"ishmael_daughter_4": {"bunk_edge": "BunkNorth4"},
		"sariah": {"bed": "BunkNorth5", "berth": BunkBed.BOTTOM, "awake": true},
		"sister_2": {"bed": "BunkNorth5", "berth": BunkBed.TOP},
		"ishmael_son_2": {"deck": LOWER, "at": Vector2(304, 150), "facing": "right", "sit": true},
		"ishmael_daughter_1": {"deck": LOWER, "at": Vector2(336, 150), "facing": "left", "sit": true},
		"ishmael_daughter_2": {"bed": "BunkSouth3", "berth": BunkBed.TOP},
		"ishmael_daughter_3": {"bed": "BunkSouth5", "berth": BunkBed.TOP},
		"jacob": {"deck": LOWER, "at": Vector2(110, 150), "facing": "right", "habit": Meander.new(6.0)},
		"joseph": {"deck": LOWER, "at": Vector2(128, 172), "facing": "left", "habit": Meander.new(6.0)},
	}

# The family prayer at the bow. Lehi stands at the bow end of the open deck
# between the fruit crates, facing the others: the rest in the gap between
# the crates and the stairwell, and along the deck north and south of the
# stairwell. Nephi has his place among them (the Ship's pixels). Most face
# Lehi, west; Nephi's sister, already out at the prow, turns round to him.
const LEHI_SPOT := Vector2(40, 110)
const NEPHI_SPOT := Vector2(128, 112)
const PRAYER_SPOTS := {
	"lehi": [LEHI_SPOT, "right"],
	"sister_1": [Vector2(-16, 106), "right"],
	"sariah": [Vector2(72, 108), "left"],
	"ishmael_wife": [Vector2(100, 102), "left"],
	"sam": [Vector2(106, 130), "left"],
	"jacob": [Vector2(130, 140), "left"],
	"joseph": [Vector2(110, 156), "left"],
	"ishmael_daughter_5": [Vector2(150, 74), "left"],
	"sister_2": [Vector2(174, 72), "left"],
	"zoram": [Vector2(198, 72), "left"],
	"ishmael_daughter_1": [Vector2(222, 72), "left"],
	"ishmael_son_1": [Vector2(246, 72), "left"],
	"laman": [Vector2(112, 180), "left"],
	"lemuel": [Vector2(136, 182), "left"],
	"ishmael_son_2": [Vector2(160, 182), "left"],
	"ishmael_daughter_2": [Vector2(184, 182), "left"],
	"ishmael_daughter_3": [Vector2(208, 182), "left"],
	"ishmael_daughter_4": [Vector2(232, 182), "left"],
}

# The way round the stairwell from its top (STAIR_TOP) or from midship: up
# its east end and along the deck north of it, or along the deck south of
# it. Spots between the crates and the stairwell are reached from the north
# side, down past the stairwell's corner.
const NORTH_WAY: Array[Vector2] = [Vector2(266, 124), Vector2(266, 82)]
const SOUTH_WAY: Array[Vector2] = [Vector2(266, 172)]
const BOW_GAP_WAY: Array[Vector2] = [Vector2(266, 124), Vector2(266, 82), Vector2(142, 82), Vector2(132, 102)]
const BOW_GAP_SOUTH_WAY: Array[Vector2] = [Vector2(266, 172), Vector2(132, 172)]

# The order they come, and seconds between them setting off, so they file
# up the stairs one by one. Lehi leads, with Sariah on his arm, slow, as she
# is unwell; then the hold's people nearest the stairs.
const GATHER_ORDER: Array[String] = ["lehi", "sariah", "ishmael_wife", "jacob", "joseph", "ishmael_son_2",
	"ishmael_daughter_1", "ishmael_daughter_5", "ishmael_daughter_2", "ishmael_daughter_4",
	"sister_2", "ishmael_daughter_3"]
const GATHER_GAP_SECONDS := 0.7
const GATHER_SPEED := 5.0
const SARIAH_SPEED := 3.5
# The longest the gathering may take once Nephi is there.
const GATHER_SECONDS_MOST := 30.0

# Where Nephi has come to the bow (the Ship's pixels): out on deck west of the
# stairwell's rail (x 160). Not a circle round the bow, which reached into the
# stairwell: coming up the stairs counted, and his walk to his place took him
# back through the rail and down into the hold.
const BOW_AREA := Rect2(24, 56, 128, 152)

# Seconds they stand with arms folded before it fades.
const PRAYER_SECONDS := 4.0

func _init() -> void:
	id = "ship_dusk"
	title = "Lamps at Dusk"
	starts_after = "ship_at_sea"
	ends_on = END_ON_CUTSCENE
	set_id = "ship_at_sea"

func setup(w):
	super(w)
	disablePlayerControls()
	await setTimeOfDay(AFTERNOON, 0.0)
	set_lanterns_lit(false)
	fire_stones().put_back()
	fire_stones().collectable = false
	stage(afternoon())
	place_player(UPPER, NEPHI_START, "up")

func play():
	await endCutscene(false, true)
	disablePlayerControls()
	var sam := person("sam")
	faceEachOther(getPlayer(), sam)
	# The sun goes down while they talk, and dusk deepens while he works.
	setTimeOfDay(EVENING, EVENING_SECONDS, Tween.EASE_OUT)
	await show_dialogue("dusk_doing_great")
	await show_dialogue("dusk_light_lamps")
	sam.release()

	await _light_the_lamps()
	await _return_the_stones()

	# Lehi, on his bunk's edge, calls everyone up.
	var lehi := person("lehi")
	out_of_bed(lehi)
	faceEachOther(getPlayer(), lehi)
	await show_dialogue("dusk_gather")
	lehi.release()

	_everyone_to_the_bow()
	world.setQuest("quest_gather_at_bow")
	enablePlayerControls()
	await waitForPlayerInArea(UPPER, BOW_AREA)
	disablePlayerControls()
	world.setQuest("")
	await walkPlayerTo(on_ship(NEPHI_SPOT) / 32.0, "left")
	var places := {}
	for cast_name in PRAYER_SPOTS:
		places[person(cast_name)] = PRAYER_SPOTS[cast_name]
	await settle(places, GATHER_SECONDS_MOST)
	await delay(0.5)

	person("lehi").hold("right")
	await show_dialogue("dusk_family_prayer")
	for cast_name in PRAYER_SPOTS:
		person(cast_name).fold_hands()
	await startPraying()
	await delay(PRAYER_SECONDS)
	await fade_out_and_hold()
	stopPraying()

# --- The lamps ---

# The fire stones from the crate in the hold, then up to strike a light at
# each upper lamp.
func _light_the_lamps() -> void:
	world.setQuest("quest_get_fire_stones")
	var stones := fire_stones()
	stones.collectable = true
	setPickupList(stones.item.name)
	setPickupLimit(1)
	enablePlayerControls()
	await waitForItemAdded(stones.item.name)
	setPickupList()

	for lantern_name in LANTERNS:
		lantern(lantern_name).lightable = true
	var goal := setGuidance(_nearest_unlit_lantern)
	var left := _unlit_count()
	while left > 0:
		world.setQuest("quest_lamps_left", "", left)
		while _unlit_count() == left:
			await nextFrame()
		left = _unlit_count()
	clearGuidance(goal)

# And back down to set them on their crate, which leaves him by Lehi's bunk.
func _return_the_stones() -> void:
	world.setQuest("quest_return_fire_stones")
	var stones := fire_stones()
	await waitForPlayerOnDeck(LOWER, func() -> Vector2: return stones.interact_point(), STONES_REACH)
	disablePlayerControls()
	world.setQuest("")
	var player = getPlayer()
	faceToward(player, stones)
	# One work cycle (player.gd), the stones set down halfway through it.
	player.play_work(SET_DOWN_SECONDS)
	await delay(SET_DOWN_SECONDS * 0.5)
	emptyBackpack()
	stones.put_back()
	stones.collectable = false
	await delay(SET_DOWN_SECONDS * 0.5)

func _unlit_count() -> int:
	return LANTERNS.filter(func(each: String) -> bool: return not lantern(each).lit).size()

# Where a prayer for guidance points: the nearest lamp not yet lit, or nowhere.
func _nearest_unlit_lantern() -> Variant:
	var from: Vector2 = getPlayer().global_position
	var best: Variant = null
	for lantern_name in LANTERNS:
		var each := lantern(lantern_name)
		if each.lit:
			continue
		if best == null or from.distance_to(each.global_position) < from.distance_to(best):
			best = each.global_position
	return best

# --- Gathering ---

# Everyone sets off for their place at the bow: the hold's people one after
# another up the stairs, those on deck straight there.
func _everyone_to_the_bow() -> void:
	var wait := 0.0
	for cast_name in GATHER_ORDER:
		_go_to_bow(cast_name, wait)
		wait += GATHER_GAP_SECONDS
	for cast_name in PRAYER_SPOTS:
		if cast_name in GATHER_ORDER:
			continue
		_go_to_bow(cast_name, randf_range(0.0, 1.5))

func _go_to_bow(cast_name: String, wait: float) -> void:
	await delay(wait)
	var npc := person(cast_name)
	var plan: Array = PRAYER_SPOTS[cast_name]
	var spot: Vector2 = plan[0]
	var speed := SARIAH_SPEED if cast_name == "sariah" else GATHER_SPEED
	await climb_up(npc, _way_to(npc, spot) + [spot], plan[1], speed)

# The way round the stairwell to a spot at the bow, from the top of the
# stairs or wherever on deck they are.
func _way_to(npc: Npc, spot: Vector2) -> Array:
	var from := npc.position if deck_of(npc) == UPPER else STAIR_TOP
	var north := spot.y < 96.0
	var in_gap := _in_bow_gap(spot)
	# Already among the crates at the bow, as Nephi's sister is.
	if in_gap and _in_bow_gap(from):
		return []
	# Already on the same side of the stairwell, west of its east end.
	if from.x < 260.0:
		if north and from.y < 96.0:
			return []
		if not north and not in_gap and from.y > 160.0:
			return []
	if in_gap:
		return BOW_GAP_SOUTH_WAY.duplicate() if spot.y > 128.0 else BOW_GAP_WAY.duplicate()
	if north:
		return NORTH_WAY.duplicate()
	return SOUTH_WAY.duplicate()

# Between the crates and the stairwell, or out past them at the prow.
func _in_bow_gap(spot: Vector2) -> bool:
	return spot.x < 160.0 and spot.y >= 90.0 and spot.y < 168.0
