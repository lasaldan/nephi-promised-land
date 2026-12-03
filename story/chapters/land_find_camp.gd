extends ShipChapter

# The first steps ashore (1 Nephi 18:23). It takes up from land_arrival with
# no fade (land_arrival.hands_over): the beach that morning, the ship moored
# off it, the family standing about on the sand where they came ashore,
# taking in the land (LookAbout), and Nephi by Lehi at the foot of the plank,
# all where they already stand. From a save it fades in on the same scene.
# Nephi goes inland, free, to find the valley from his vision, the clearing
# where the camp's fire pit will be (the PromisedLand's Camp stage,
# land_camp). There the camera draws back over the bend in the stream and his
# vision comes up on the scroll, so the player sees it is the place. He comes
# back to tell Lehi, and Lehi welcomes them home. It fades out on that, and
# land_camp unloads the ship.
#
# It plays on the ShipAtSea Set beside the PromisedLand, like land_arrival
# and land_camp, the ship moored off the beach. From a save, everyone stands
# on land_arrival's BEACH_SPOTS, each on their own (ASHORE), Lehi on its
# LEHI_SPOT, so it opens on the beach as land_arrival left it.

const Arrival := preload("res://story/chapters/land_arrival.gd")

# The Settlement stage (world/promised_land/settlement.gd): the land untouched.
const SETTLEMENT_STAGE := 0

# From a save: who stands on each of land_arrival's BEACH_SPOTS, in their
# order (Lehi stands on its LEHI_SPOT).
const ASHORE: Array[String] = [
	"ishmael_daughter_3", "ishmael_daughter_2", "ishmael_son_1", "sister_1",
	"lemuel", "laman", "sam", "zoram", "ishmael_daughter_5", "ishmael_wife",
	"ishmael_daughter_4", "sister_2", "ishmael_daughter_1", "ishmael_son_2",
	"sariah", "jacob", "joseph",
]
# From a save: Nephi just off the foot of the plank, by Lehi, looking at him
# (the PromisedLand's pixels).
const NEPHI_START := Vector2(462, 30)

# The clearing inland where the camp's fire pit will be (the PromisedLand's
# tiles: its Firepit, in the Camp stage), and how near (tiles) Nephi comes
# to it to have found the place; then how near Lehi he comes back to tell him.
const CAMP := Vector2(27.5, -36.5)
const CAMP_REACH := 3.0
const LEHI_REACH := 1.6

# Once he is there, the camera draws back over the valley (VALLEY_VIEW, the
# PromisedLand's tiles, at VALLEY_ZOOM): the stream running east, bending
# south past the clearing and west again below it, as in his vision. After
# VALLEY_SECONDS the vision itself (VISION) comes up on the scroll, stays
# VISION_SECONDS once it has faded in, and rolls away; then the camera comes
# back in to Nephi. ZOOM_SECONDS each way.
const VALLEY_VIEW := Vector2(20, -31.5)
const VALLEY_ZOOM := 0.4
const ZOOM_SECONDS := 3.0
const VALLEY_SECONDS := 3.0
const VISION := preload("res://story/pictures/promised_land.jpeg")
const VISION_SECONDS := 5.0

func _init() -> void:
	id = "land_find_camp"
	title = "The Valley"
	starts_after = "land_arrival"
	ends_on = END_ON_CUTSCENE
	set_id = "ship_at_sea"

# Straight on from land_arrival (the ship already moored), rather than from
# a save: nothing moves, and nothing fades.
var _continuing := false

# Everything up to the people happens in the one frame, with no await, so on
# from land_arrival the ship never shows afloat or the plank stowed
# (ShipChapter.setup() does both) before it is moored again.
func setup(w):
	_continuing = (w.ship as ShipSway).moored
	super(w)
	disablePlayerControls()
	set_lanterns_lit(false)
	calm_at_once()
	storm_mess().clear()
	SoreWrists.clear_from(getPlayer())
	world.music.stop()

	# The land, untouched yet, and the ship moored off its beach as
	# land_arrival left it.
	land().activate()
	Settlement.of(land()).show_stage(SETTLEMENT_STAGE)
	(world.get_node("Chapters/ShipAtSea/ParallaxSea") as CanvasItem).visible = false
	ship().anchor = ship().get_parent().to_local(land().to_global(Arrival.ARRIVAL_AT * 32))
	plank().enabled = true
	set_gangway_open(true)
	ship().moor()
	var cribs := bassinets()
	cribs.left_baby = false
	cribs.right_baby = false
	cribs.fuss_every = Vector2.ZERO
	WorldNavigation.rebuild_soon(world)

	if _continuing:
		# Where they stand; Lehi, who spoke, looks about with the rest.
		person("lehi").set_habit(LookAbout.new(Arrival.TAKING_IT_IN))
		return

	await setTimeOfDay(Arrival.MORNING, 0.0)
	for i in ASHORE.size():
		_place_ashore(ASHORE[i], Arrival.BEACH_SPOTS[i])
	_place_ashore("lehi", Arrival.LEHI_SPOT)

	var player := getPlayer()
	player.global_position = land().to_global(NEPHI_START)
	player.facing = "left"
	player.visible = true
	(world.player.get_node("Camera") as Camera2D).reset_smoothing()

func play():
	if not _continuing:
		screenFade().fade_in()
		await delay(1.0)
	showHud()

	# Inland, free, to the valley from his vision: the clearing where the
	# fire pit will be.
	enablePlayerControls()
	world.setQuest("quest_find_camp")
	await waitForPlayerAt(land_tile(CAMP), CAMP_REACH)
	disablePlayerControls()
	world.setQuest("")
	await _look_over_the_valley()
	await show_dialogue("arrival_found_camp")
	enablePlayerControls()

	# Back to tell Lehi, who welcomes them home.
	var lehi := person("lehi")
	world.setQuest("quest_return_to_lehi")
	await waitForPlayerNear(lehi, LEHI_REACH)
	disablePlayerControls()
	world.setQuest("")
	lehi.hold()
	faceEachOther(getPlayer(), lehi)
	await show_dialogue("arrival_welcome_home")
	await fade_out_and_hold()

# Out over the valley from where Nephi's camera is, the vision on the scroll,
# and back in to him at his camera's zoom, so handing back shows no jump.
func _look_over_the_valley() -> void:
	var own := world.player.get_node("Camera") as Camera2D
	var cam := world.get_node("Cutscene/Camera") as Camera2D
	var parent := cam.get_parent() as Node2D
	await startCutsceneAt(parent.to_local(own.get_screen_center_position()) / 32.0, false, false)
	cam.zoom = own.zoom
	await _move_camera(cam, parent.to_local(land().to_global(VALLEY_VIEW * 32)), Vector2.ONE * VALLEY_ZOOM)
	await delay(VALLEY_SECONDS)

	await showPicture(VISION)
	await waitForScrollImage()
	await delay(VISION_SECONDS)
	await hideScroll()

	# Back to where his camera settles on him (it trailed him a little as
	# he walked in, and reset_smoothing() snaps it there).
	await _move_camera(cam, parent.to_local(own.get_target_position()), own.zoom)
	await endCutscene(false, false)
	# Snap off the trail first, then scroll, or the first frame scrolls to
	# where the camera trailed before the cutscene.
	own.reset_smoothing()
	own.force_update_scroll()
	cam.zoom = Vector2.ONE

func _move_camera(cam: Camera2D, to: Vector2, zoom: Vector2) -> void:
	var tween: Tween = world.create_tween().set_parallel() \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(cam, "position", to, ZOOM_SECONDS)
	tween.tween_property(cam, "zoom", zoom, ZOOM_SECONDS)
	await tween.finished

# On the sand at spot (the PromisedLand's pixels), looking about at the land,
# however land_arrival or a save left them.
func _place_ashore(cast_name: String, spot: Vector2) -> void:
	var npc := person(cast_name)
	if npc == null:
		return
	out_of_bed(npc)
	to_world(npc)
	npc.reappear()
	npc.release()
	npc.set_habit(null)
	npc.modulate.a = 1.0
	npc.global_position = land().to_global(spot)
	npc.facing = "up"
	npc.set_habit(LookAbout.new(Arrival.TAKING_IT_IN))

# --- Finding things ---

func land() -> ChapterContent:
	return world.get_node("Chapters/PromisedLand") as ChapterContent

# A place in the PromisedLand's tiles as tiles in the world.
func land_tile(tiles: Vector2) -> Vector2:
	return world.to_local(land().to_global(tiles * 32)) / 32.0
