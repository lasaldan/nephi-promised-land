extends ShipChapter

# The ship comes to the promised land (1 Nephi 18:23). A first cut, to build
# the land around: it fades in from ship_tidy's black on the ship sailing in
# from the east along the shore, the family at the north rail looking at the
# land, and the ship comes to rest just off the beach. Then it holds, Nephi
# free to walk the deck.
#
# It runs on the ShipAtSea Set with the PromisedLand Set
# (world/promised_land/promised_land.tscn, Chapters/PromisedLand) shown beside
# it, the way the intro shows the Coast for the ship leaving Bountiful. The
# open sea under ShipAtSea is hidden, since the land has its own water, and the
# ship is moved there (ShipSway.anchor) and sails in along it.
#
# Still to come from STORY_SCRIPT.txt: the small islands it passes (painted in
# the land's water), the sail taken up, the gangplank, "and we went forth upon
# the land" (18:23), and the chapters ashore on the promised_land Set.

const LAND := "promised_land"
const MORNING := 9.5

# In the PromisedLand's own tiles. Where the ship comes into view, east along
# the shore, and where it comes to rest, its north rail two tiles of water off
# the beach (the ship's tiles run -8..17 across and -1..8 down from here).
const ARRIVAL_FROM := Vector2(64, 5)
const ARRIVAL_AT := Vector2(8, 3)
const ARRIVAL_SECONDS := 24.0
# Seconds on the ship before it starts in, and at rest before Nephi is free.
const OPENING_SECONDS := 2.0
const AT_REST_SECONDS := 3.0

# The camera follows this spot on the ship (its pixels), zoomed out to take
# in the whole ship and, at rest, the beach above it.
const SHIP_VIEW := Vector2(160, -10)
const VIEW_ZOOM := 0.6

const HELMSMAN := "ishmael_son_1"
const HELM_SPOT := Vector2(520, 96)
# Nephi at the north rail beside his wife.
const NEPHI_AT_RAIL := Vector2(294, 70)

# Everyone who can be is up on deck at the north rail, looking at the land
# (the Ship's pixels), Ishmael's son at the helm. The rest stay below.
func on_deck() -> Dictionary:
	var plan := {HELMSMAN: {"deck": UPPER, "at": HELM_SPOT, "facing": "left", "habit": Tend.new("left")}}
	var rail := {
		"lehi": Vector2(136, 76), "sariah": Vector2(158, 74),
		"jacob": Vector2(182, 70), "joseph": Vector2(204, 68),
		"sam": Vector2(228, 68), "ishmael_daughter_5": Vector2(270, 70),
		"zoram": Vector2(360, 70), "sister_1": Vector2(384, 70),
		"laman": Vector2(430, 72), "lemuel": Vector2(454, 74),
	}
	for cast_name in rail:
		plan[cast_name] = {"deck": UPPER, "at": rail[cast_name], "facing": "up"}
	return plan

func _init() -> void:
	id = "land_arrival"
	title = "The Promised Land"
	starts_after = "ship_tidy"
	ends_on = END_ON_HOLD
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
	await screenFade().fade_in()
	await delay(OPENING_SECONDS)

	# In along the shore, slowing to a stop off the beach, the camera with it.
	var sail: Tween = world.create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	sail.tween_property(ship(), "anchor", in_land(ARRIVAL_AT), ARRIVAL_SECONDS)
	while sail.is_running():
		camera().position = _view()
		await nextFrame()
	camera().position = _view()
	await delay(AT_REST_SECONDS)

	await endCutscene(false, false)
	camera().zoom = Vector2.ONE
	# Nephi's own camera was left behind while the ship sailed; put it on him
	# rather than have it glide the whole way.
	var own := world.get_node("Player/Camera") as Camera2D
	own.force_update_scroll()
	own.reset_smoothing()
	enablePlayerControls()

# --- Finding things ---

func land() -> ChapterContent:
	return world.get_node("Chapters/PromisedLand") as ChapterContent

func camera() -> Camera2D:
	return world.get_node("Cutscene/Camera") as Camera2D

func sea() -> CanvasItem:
	return world.get_node("Chapters/ShipAtSea/ParallaxSea") as CanvasItem

# A place in the PromisedLand's tiles, as a ShipSway.anchor.
func in_land(tiles: Vector2) -> Vector2:
	return ship().get_parent().to_local(land().to_global(tiles * 32))

# Where the camera looks, in world pixels: SHIP_VIEW on the ship, without its
# rocking.
func _view() -> Vector2:
	return ship().get_parent().to_global(ship().anchor + SHIP_VIEW)
