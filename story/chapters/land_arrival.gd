extends ShipChapter

# The ship comes to the promised land (1 Nephi 18:23). A first cut, to build
# the land around: it fades in from ship_tidy's black on the ship already
# under way, sailing in from the east along the shore, the family at the north rail looking at the
# land, and the ship comes to rest just off the beach, run aground on the
# shallows: its heave and roll die away as it slows, and it sits still on
# the sand as it stops. The gangplank is run out from the north rail toward
# the beach, and the family go ashore: those on deck in turn along the deck
# behind the rail and down the plank, the hold's people up the stairs after
# them (the babies carried with them), and they gather on the sand looking
# at the land. Then the camera comes in to Nephi, free to follow them, and
# the chapter ends when he finds the open ground inland for the fields
# (land_planting).
#
# It runs on the ShipAtSea Set with the PromisedLand Set
# (world/promised_land/promised_land.tscn, Chapters/PromisedLand) shown beside
# it, the way the intro shows the Coast for the ship leaving Bountiful. The
# open sea under ShipAtSea is hidden, since the land has its own water, and the
# ship is moved there (ShipSway.anchor) and sails in along it.
#
# Still to come from STORY_SCRIPT.txt: the small islands it passes (painted in
# the land's water), the sail taken up, and the chapters ashore on the
# promised_land Set.

const LAND := "promised_land"
# The Settlement stage (world/promised_land/settlement.gd): the land untouched.
const SETTLEMENT_STAGE := 0
const MORNING := 9.5

# In the PromisedLand's own tiles. Where the ship comes into view, east along
# the shore, and where it comes to rest, its north rail two tiles of water off
# the beach (the ship's tiles run -8..17 across and -1..8 down from here).
const ARRIVAL_FROM := Vector2(64, 5)
const ARRIVAL_AT := Vector2(8, 3)
const ARRIVAL_SECONDS := 24.0
# The last seconds of the way in, while the keel finds the sand and the
# ship's heave and roll (ShipSway.amount) ease away to nothing.
const GROUNDING_SECONDS := 9.0
# Seconds the fade in from black takes, the ship sailing all the while.
const FADE_IN_SECONDS := 1.5
# Seconds at rest before the gangplank goes out, the seconds it takes to
# slide out from the rail, and how far (pixels, toward the beach) it slides.
const PLANK_AFTER_SECONDS := 0.6
const PLANK_SECONDS := 0.7
const PLANK_SLIDE := 12.0
# Seconds at rest after that before they start ashore, and once they are all
# ashore, the seconds the camera takes to ease in from the whole ship to
# Nephi at the usual zoom, before he is free.
const AT_REST_SECONDS := 1.0
const ZOOM_IN_SECONDS := 3.0

# The way ashore (the Ship's pixels): along the deck behind the rail
# (DECK_LANE_Y, clear of those still at it and of Nephi), to the head of the
# gangplank, out over the hull where the gangway opens (Deck tile 6,1:
# ShipChapter.set_gangway_open()), and down the plank to its foot on the sand.
const DECK_LANE_Y := 88.0
const PLANK_HEAD := Vector2(208, 88)
const PLANK_FOOT := Vector2(208, -56)
const PLANK_SPEED := 2.5
# How far past the head of the plank (pixels) each is before the next steps on.
const PLANK_SPACING := 36.0
# Seconds between those on deck reaching the head of the plank, and between
# the hold's people setting off for the stairs.
const ASHORE_GAP_SECONDS := 0.8
const FROM_HOLD_GAP_SECONDS := 0.5
# The longest the camera waits for the whole family to get ashore before it
# goes on to Nephi; anyone still on the way carries on to their place.
const ASHORE_SECONDS_MOST := 75.0
# From the top of the stairs round the stairwell's east end to the deck lane.
const FROM_STAIRS: Array[Vector2] = [Vector2(266, 124), Vector2(266, DECK_LANE_Y)]
# The helmsman, from the helm forward to the deck lane.
const FROM_HELM: Array[Vector2] = [Vector2(470, DECK_LANE_Y)]

# Where they gather on the sand looking inland, in the PromisedLand's pixels
# (where their feet are): two loose rows either side of the foot of the
# plank, clear of the bushes at tiles (13, 1), (13, -2) and (19, 0).
# Each takes the one farthest from the plank still free as they step off,
# so nobody walks through anyone already standing.
const BEACH_SPOTS: Array[Vector2] = [
	Vector2(300, -24), Vector2(328, -24), Vector2(356, -24), Vector2(384, -24),
	Vector2(412, -24), Vector2(440, -24), Vector2(496, -24), Vector2(524, -24),
	Vector2(552, -24), Vector2(580, -24),
	Vector2(290, 8), Vector2(318, 8), Vector2(346, 8), Vector2(374, 8),
	Vector2(500, 8), Vector2(528, 8), Vector2(556, 8), Vector2(584, 8),
]

# The camera follows this spot on the ship (its pixels), zoomed out to take
# in the whole ship and, at rest, the beach above it.
const SHIP_VIEW := Vector2(160, -10)
const VIEW_ZOOM := 0.6

# The open ground inland where the fields will go (the PromisedLand's
# tiles), and how near (tiles) Nephi comes to it to end the chapter.
const FIELDS := Vector2(5, -30)
const FIELDS_REACH := 4.0

const HELMSMAN := "ishmael_son_1"
const HELM_SPOT := Vector2(520, 96)
# Nephi at the north rail beside his wife.
const NEPHI_AT_RAIL := Vector2(294, 70)

# Everyone who can be is up on deck at the north rail, looking at the land
# (the Ship's pixels), Ishmael's son at the helm. The rest are below, up and
# about in the hold, getting ready to go ashore (FROM_HOLD).
const RAIL := {
	"lehi": Vector2(136, 76), "sariah": Vector2(158, 74),
	"jacob": Vector2(182, 70), "joseph": Vector2(204, 68),
	"sam": Vector2(228, 68), "ishmael_daughter_5": Vector2(270, 70),
	"zoram": Vector2(360, 70), "sister_1": Vector2(384, 70),
	"laman": Vector2(430, 72), "lemuel": Vector2(454, 74),
}
const FROM_HOLD := {
	"ishmael_wife": [Vector2(140, 150), "right"],
	"sister_2": [Vector2(124, 196), "right"],
	"ishmael_daughter_4": [Vector2(150, 214), "up"],
	"ishmael_daughter_1": [Vector2(290, 150), "left"],
	"ishmael_son_2": [Vector2(318, 186), "left"],
	"ishmael_daughter_2": [Vector2(300, 214), "up"],
	"ishmael_daughter_3": [Vector2(350, 150), "left"],
}

func on_deck() -> Dictionary:
	var plan := {HELMSMAN: {"deck": UPPER, "at": HELM_SPOT, "facing": "left", "habit": Tend.new("left")}}
	for cast_name in RAIL:
		plan[cast_name] = {"deck": UPPER, "at": RAIL[cast_name], "facing": "up"}
	for cast_name in FROM_HOLD:
		var place: Array = FROM_HOLD[cast_name]
		plan[cast_name] = {"deck": LOWER, "at": place[0], "facing": place[1]}
	return plan

func _init() -> void:
	id = "land_arrival"
	title = "The Promised Land"
	starts_after = "ship_tidy"
	ends_on = END_ON_CUTSCENE
	set_id = "ship_at_sea"

func setup(w):
	super(w)
	disablePlayerControls()
	await setTimeOfDay(MORNING, 0.0)
	set_lanterns_lit(false)
	calm_at_once()
	storm_mess().clear()
	SoreWrists.clear_from(getPlayer())
	world.music.stop()

	# The land beside the ship, and the ship in the land's water.
	land().activate()
	# The land as they find it: no settlement yet (world/promised_land/settlement.gd).
	Settlement.of(land()).show_stage(SETTLEMENT_STAGE)
	sea().visible = false
	ship().anchor = in_land(ARRIVAL_FROM)
	WorldNavigation.rebuild_soon(world)

	stage(on_deck())
	place_player(UPPER, NEPHI_AT_RAIL, "up")
	# The deck carries Nephi with it on the next physics frame.
	await world.get_tree().physics_frame
	await world.get_tree().physics_frame
	startCutsceneAt(_view() / 32.0, false, false)
	camera().zoom = Vector2(VIEW_ZOOM, VIEW_ZOOM)

func play():
	# In along the shore, slowing to a stop off the beach, the camera with it.
	# It sets off at full speed behind the black and fades in under way.
	var sail: Tween = world.create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	sail.tween_property(ship(), "anchor", in_land(ARRIVAL_AT), ARRIVAL_SECONDS)
	# Aground: still by the time it stops. (ShipChapter.setup() sets it back.)
	sail.parallel().tween_property(ship(), "amount", 0.0, GROUNDING_SECONDS) \
			.set_delay(ARRIVAL_SECONDS - GROUNDING_SECONDS).set_ease(Tween.EASE_IN_OUT)
	screenFade().fade_in(FADE_IN_SECONDS)
	while sail.is_running():
		camera().position = _view()
		await nextFrame()
	camera().position = _view()
	await delay(PLANK_AFTER_SECONDS)
	await _run_out_the_plank()
	_moor()
	await delay(AT_REST_SECONDS)
	await _go_ashore()

	# In to Nephi at his own camera's zoom, so handing over to it shows no jump.
	var own := world.player.get_node("Camera") as Camera2D
	var ease_in: Tween = world.create_tween().set_parallel() \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	ease_in.tween_property(camera(), "zoom", own.zoom, ZOOM_IN_SECONDS)
	ease_in.tween_property(camera(), "position",
			camera().get_parent().to_local(world.player.global_position), ZOOM_IN_SECONDS)
	await ease_in.finished

	# Nephi's own camera was left behind while the ship sailed; put it on him
	# rather than have it glide the whole way.
	await endCutscene(false, false)
	own.force_update_scroll()
	own.reset_smoothing()
	camera().zoom = Vector2.ONE
	enablePlayerControls()

	# Free to look around, then inland to the open ground by the river for
	# the fields (land_planting), and the screen goes dark for the next day.
	world.setQuest("quest_find_field")
	await waitForPlayerAt(land_tile(FIELDS), FIELDS_REACH)
	world.setQuest("")
	disablePlayerControls()
	await fade_out_and_hold()

# The gangplank slides out from under the north rail toward the beach,
# fading in as it comes.
func _run_out_the_plank() -> void:
	var gangplank := plank()
	var home := gangplank.position
	gangplank.position = home + Vector2(0, PLANK_SLIDE)
	gangplank.modulate.a = 0.0
	gangplank.enabled = true
	set_gangway_open(true)
	var tween: Tween = world.create_tween().set_parallel()
	tween.tween_property(gangplank, "position", home, PLANK_SECONDS) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(gangplank, "modulate:a", 1.0, PLANK_SECONDS * 0.5)
	await tween.finished
	WorldNavigation.rebuild_soon(world)

# --- Going ashore ---

# Who stepped onto the plank last, so the next waits for them to get ahead.
var _on_plank_last: Npc
# The BEACH_SPOTS not yet taken, in world pixels, farthest from the plank
# first.
var _beach_free: Array[Vector2] = []
var _ashore_count := 0

# Everyone but Nephi down the plank onto the sand, then held looking inland.
# Those on deck are in the world already (_moor()); the hold's people come
# into it as they step onto the plank.
func _go_ashore() -> void:
	var foot := upper().to_global(PLANK_FOOT)
	_beach_free.clear()
	for spot in BEACH_SPOTS:
		_beach_free.append(land().to_global(spot))
	_beach_free.sort_custom(func(a: Vector2, b: Vector2) -> bool:
		return a.distance_to(foot) > b.distance_to(foot))
	_ashore_count = 0
	_on_plank_last = null

	# Those on deck, nearest the plank first, each setting off so as to
	# reach its head ASHORE_GAP_SECONDS after the one before.
	var ways := {}
	for cast_name in RAIL:
		ways[person(cast_name)] = [Vector2(RAIL[cast_name].x, DECK_LANE_Y), PLANK_HEAD]
	ways[person(HELMSMAN)] = FROM_HELM + [PLANK_HEAD]
	var order: Array = ways.keys()
	order.sort_custom(func(a: Npc, b: Npc) -> bool:
		return _way_length(a, ways[a]) < _way_length(b, ways[b]))
	var starts := {}
	var earliest := INF
	for i in order.size():
		var npc: Npc = order[i]
		starts[npc] = i * ASHORE_GAP_SECONDS - _way_length(npc, ways[npc]) / (WALK_SPEED * 32.0)
		earliest = minf(earliest, starts[npc])
	for npc: Npc in order:
		_ashore_after(starts[npc] - earliest, npc, ways[npc])

	# The hold's people up the stairs after them, with the babies.
	var cribs := bassinets()
	cribs.hush(Bassinets.LEFT)
	cribs.hush(Bassinets.RIGHT)
	cribs.left_baby = false
	cribs.right_baby = false
	var turn := 0
	for cast_name in FROM_HOLD:
		_ashore_after(turn * FROM_HOLD_GAP_SECONDS, person(cast_name), FROM_STAIRS + [PLANK_HEAD])
		turn += 1

	var total := order.size() + FROM_HOLD.size()
	var waited := 0.0
	while _ashore_count < total and waited < ASHORE_SECONDS_MOST:
		await nextFrame()
		waited += world.get_physics_process_delta_time()

# way is in the Ship's pixels, to the head of the plank.
func _ashore_after(seconds: float, npc: Npc, way: Array) -> void:
	if seconds > 0.0:
		await delay(seconds)
	if deck_of(npc) == LOWER:
		# Up the stairs onto the upper deck (climb_up puts them under it), and
		# on along the way.
		await climb_up(npc, way)
	else:
		await walk_route(npc, _from_ship(npc, way))
	to_world(npc)
	# Down the plank in turn, drawn over it (it is one piece, sorted where
	# its middle is, so it would otherwise cover anyone on its upper half).
	var head := upper().to_global(PLANK_HEAD)
	while is_instance_valid(_on_plank_last) and _on_plank_last != npc \
			and _on_plank_last.global_position.y > head.y - PLANK_SPACING:
		await nextFrame()
	_on_plank_last = npc
	npc.z_index = 1
	await walk_route(npc, _from_ship(npc, [PLANK_FOOT]), "", PLANK_SPEED)
	npc.z_index = 0
	var spot: Vector2 = _beach_free.pop_front() if not _beach_free.is_empty() \
			else upper().to_global(PLANK_FOOT + Vector2(0, -24))
	await walk_route(npc, [npc.get_parent().to_local(spot)], "up")
	_ashore_count += 1

# Points on the ship (its pixels) where they are for npc, in whatever they
# stand in now (the world, or a deck).
func _from_ship(npc: Npc, points: Array) -> Array:
	var here: Array = []
	for point: Vector2 in points:
		here.append(npc.get_parent().to_local(upper().to_global(point)))
	return here

# How far (pixels) along the way (the Ship's pixels) from where they stand.
func _way_length(npc: Npc, way: Array) -> float:
	var length := 0.0
	var from := upper().to_local(npc.global_position)
	for point: Vector2 in way:
		length += from.distance_to(point)
		from = point
	return length

# The ship is at rest for good: it stops swaying and carrying anyone, Nephi
# goes back into the world, and so does everyone on the upper deck. Those in
# the hold stay under it (so it still hides them) until they come up.
func _moor() -> void:
	ship().moor()
	for cast_name in PEOPLE:
		var npc := person(cast_name)
		if npc and deck_of(npc) == UPPER:
			to_world(npc)
	# The deck kept Nephi's camera with him; it is in the world now too.
	(world.player.get_node("Camera") as Camera2D).reset_smoothing()

# --- Finding things ---

func land() -> ChapterContent:
	return world.get_node("Chapters/PromisedLand") as ChapterContent

func camera() -> Camera2D:
	return world.get_node("Cutscene/Camera") as Camera2D

func sea() -> CanvasItem:
	return world.get_node("Chapters/ShipAtSea/ParallaxSea") as CanvasItem

# A place in the PromisedLand's tiles as tiles in the world.
func land_tile(tiles: Vector2) -> Vector2:
	return world.to_local(land().to_global(tiles * 32)) / 32.0

# A place in the PromisedLand's tiles, as a ShipSway.anchor.
func in_land(tiles: Vector2) -> Vector2:
	return ship().get_parent().to_local(land().to_global(tiles * 32))

# Where the camera looks, in world pixels: SHIP_VIEW on the ship, without its
# rocking.
func _view() -> Vector2:
	return ship().get_parent().to_global(ship().anchor + SHIP_VIEW)
