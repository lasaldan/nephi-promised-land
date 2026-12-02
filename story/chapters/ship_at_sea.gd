extends ShipChapter

# Out on the sea, the morning after the title. Nephi starts on the upper deck,
# free to walk the ship. Its Set is Chapters/ShipAtSea: the ship, the sea, and
# whoever is already placed below decks.
#
# Nephi remembers Bountiful and goes to check on Sam at the helm. Sam says
# the ship and the Liahona are working well, and Nephi heads below to check
# on the others and the animals. At the pen, Sariah, resting in her bunk,
# asks for a banana; Nephi fetches one from the crate upstairs and brings it
# down. While he talks with her the ship drifts off course, and back at the
# helm Sam hands him the wheel to steer by the Liahona. Then Sam takes the
# wheel back, and the day goes by on black into ship_dusk.

const NEPHI_START := Vector2(3.5, 3.6)

# Who is up on deck at the start (Ship/Decks/Upper in world.tscn, placed and facing
# there): Sam at the helm, Zoram and Ishmael's son face to face by the north
# rail, talking, Laman and Lemuel side by side at the south rail, Nephi's
# sister in the bow looking west, the way the ship is going. Once Nephi is
# free, each holds that for the seconds given, then wanders a little, this
# many tiles from where they stood. The radii keep them clear of the
# stairwell's open east end, which only Nephi can use. Sam stays at the helm,
# steering: he faces west, the way the ship is going, and now and then reaches
# out to make a small turn (Tend).
const DECK_WANDER := {
	"Zoram": {"hold": TALK_SECONDS + LOOK_OUT_SECONDS, "radius": 1.5},
	"IshmaelSon1": {"hold": TALK_SECONDS + LOOK_OUT_SECONDS, "radius": 1.5},
	"Laman": {"hold": 3.0, "radius": 1.5},
	"Lemuel": {"hold": 3.0, "radius": 1.5},
	"Sister1": {"hold": 10.0, "radius": 1.0},
}

# Zoram and Ishmael's son talk on for TALK_SECONDS after Nephi is free, then
# both turn to look out over the north rail for LOOK_OUT_SECONDS before they
# wander off.
const TALK_SECONDS := 4.0
const LOOK_OUT_SECONDS := 4.0
const LOOK_OUT := ["Zoram", "IshmaelSon1"]

# Below decks most of the other adults are asleep in their bunks. A few are
# up: sitting on the edge of their (bottom) berth, by the bunk's name...
const BUNK_SITTERS := {
	"SleepingLehi": "BunkNorth1",
	"SleepingIshmaelDaughter5": "BunkNorth3",
	"SleepingIshmaelDaughter4": "BunkNorth4",
}
# ...or out of their (top) berth and sitting on the floor, facing each other
# in the light from the grate, clear of the stairs: where (on Ship/Decks/Lower, in
# pixels) and which way they face. Npc.sit_on_floor() picks the pose for a
# man or a woman.
const FLOOR_SITTERS := {
	"SleepingIshmaelSon2": {"bunk": "BunkSouth2", "spot": Vector2(304, 150), "facing": "right"},
	"SleepingIshmaelDaughter1": {"bunk": "BunkSouth1", "spot": Vector2(336, 150), "facing": "left"},
}

# The two boys, Jacob and Joseph (Ship/Decks/Lower), run about the hold this many
# tiles from where they start, which covers most of its floor.
const KIDS_WANDER := {
	"Jacob": 6.0,
	"Joseph": 6.0,
}

# Where on the raised stern Nephi must stand for a talk with Sam to start
# (Ship/Decks/Upper, in pixels): beside him, above or below him, on his side of the
# wheel. Not a circle round him, which reached past the wheel onto the stern
# steps. Keeping Nephi on Sam's side also leaves nothing between him and the
# helm when he takes the wheel.
const SAM_AREA := Rect2(508, 52, 56, 96)

# The animal pen in the hold (Ship/Decks/Lower), in tiles: about the middle of the
# chickens, goats and sheep, and how near Nephi must come on the lower deck.
# The decks share the same tiles, so standing above it does not count.
const PEN_CENTER := Vector2(16.2, 6.1)
const PEN_REACH := 2.5

# Sariah in her bunk below (Ship/Decks/Lower/SleepingSariah), awake for this
# chapter, and where Nephi must stand to hand her the banana (the Ship's
# pixels): right up at her berth, in front of her bunk (BunkNorth5, x 384 to
# 448, front edge at y 112), not in front of the next bunk or the bassinets.
const SARIAH_AREA := Rect2(388, 108, 48, 22)

# The banana crate upstairs (Ship/Decks/Upper/BananaBox, a FruitPickup in PICK
# mode, so the crate stays). It is offered only during that quest.
const BANANA := "Banana"

# The ship drifts off course while Nephi is below, this many degrees over
# this many seconds, for the steering board to put right.
const DRIFT_DEGREES := 3.0
const DRIFT_SECONDS := 8.0

# Once Sariah has her banana, wisps of fog start drifting past: every few
# seconds the fog eases to a new thin density, never above FOG_WISPS_MAX.
const FOG_WISPS_MAX := 0.2
const FOG_WISPS_SECONDS := Vector2(3.0, 6.0)

# At the helm, on Ship/Decks/Upper in pixels: where Sam stands to steer (and Nephi
# while he takes the wheel), where Sam steps aside to meanwhile, and where
# Nephi steps back to after.
const HELM_SPOT := Vector2(520, 96)
const SAM_ASIDE := Vector2(548, 124)
const NEPHI_AFTER_STEERING := Vector2(530, 134)

# Seconds the ship takes to ease back to exactly on course (heading 0) after
# Nephi steers.
const SQUARE_UP_SECONDS := 2.0

func _init() -> void:
	id = "ship_at_sea"
	title = "Ship at Sea"
	starts_after = "intro"
	ends_on = END_ON_CUTSCENE

func setup(w):
	super(w)
	disablePlayerControls()
	var player = getPlayer()
	player.set_deck(ShipStairs.Deck.UPPER)
	player.global_position = NEPHI_START * 32
	player.facing = "down"
	(world.player.get_node("Camera") as Camera2D).reset_smoothing()
	(_upper().get_node("Sam") as Npc).set_habit(Tend.new("left"))
	_sariah().pose("lie", "left")
	_sit_people_up()
	for kid in KIDS_WANDER:
		(_lower().get_node(kid) as Npc).set_habit(Meander.new(KIDS_WANDER[kid]))

func play():
	# Fade in from the black the intro's title left.
	await endCutscene(false, true)
	disablePlayerControls()
	await show_dialogue("ship_at_sea_opening")
	world.setQuest("quest_check_on_sam")
	enablePlayerControls()
	_wander_after_hold()

	var sam := _upper().get_node("Sam") as Npc
	await waitForPlayerInArea(ShipStairs.Deck.UPPER, SAM_AREA)
	disablePlayerControls()
	faceEachOther(getPlayer(), sam)
	await show_dialogue("sam_at_helm")
	# Back to the helm, looking the way the ship is going.
	sam.release()
	world.setQuest("quest_check_animals")
	enablePlayerControls()

	var hold_deck := _lower()
	await waitForPlayerOnDeck(ShipStairs.Deck.LOWER, func() -> Vector2: return hold_deck.to_global(PEN_CENTER * 32.0), PEN_REACH)
	disablePlayerControls()
	await show_dialogue("animals_settled")

	# Up to the crate for a banana.
	var crate := _upper().get_node("BananaBox") as Collectable
	crate.collectable = true
	setPickupList(BANANA)
	setPickupLimit(1)
	world.setQuest("quest_banana_for_mother")
	enablePlayerControls()
	await waitForItemAdded(BANANA)
	crate.collectable = false
	setPickupList()

	# And back down to her.
	world.setQuest("quest_banana_to_mother")
	await waitForPlayerInArea(ShipStairs.Deck.LOWER, SARIAH_AREA)
	disablePlayerControls()
	# Only Nephi turns, to the bunk: she stays lying in it.
	getPlayer().facing = "up"
	emptyBackpack()
	# Not awaited: the ship drifts while they talk and he goes back up.
	setShipHeading(DRIFT_DEGREES, DRIFT_SECONDS)
	await show_dialogue("sariah_banana")
	world.fog.drift(FOG_WISPS_MAX, FOG_WISPS_SECONDS)

	world.setQuest("quest_check_course")
	enablePlayerControls()
	await waitForPlayerInArea(ShipStairs.Deck.UPPER, SAM_AREA)
	disablePlayerControls()
	faceEachOther(getPlayer(), sam)
	await show_dialogue("sam_off_course")
	world.setQuest("")

	# Sam steps aside and Nephi takes the wheel.
	sam.go_to(SAM_ASIDE / 32.0).then_face("left")
	await walkPlayerTo(_upper().to_global(HELM_SPOT) / 32.0, "left")
	await doActivity("steer", "left")
	# The wheel leaves the ship a hair off; square it up exactly, which keeps
	# the pixel art crisp. Not awaited: it eases round as he steps back.
	setShipHeading(0.0, SQUARE_UP_SECONDS)

	# Nephi steps back while Sam returns to the helm, and the rest of the day
	# goes by on black.
	await walkPlayerTo(_upper().to_global(NEPHI_AFTER_STEERING) / 32.0, "up")
	await walkTo(sam, HELM_SPOT / 32.0)
	sam.release()
	await delay(1.5)
	await fade_out_and_hold()

func _lower() -> Node2D:
	return world.get_node("Chapters/ShipAtSea/Ship/Decks/Lower")

# BUNK_SITTERS onto their bunk's edge, FLOOR_SITTERS out of bed onto the floor.
func _sit_people_up() -> void:
	var hold_deck := _lower()
	for sitter in BUNK_SITTERS:
		var npc := hold_deck.get_node(sitter) as Npc
		(hold_deck.get_node(BUNK_SITTERS[sitter]) as BunkBed).sit_on_edge(npc)
	for sitter in FLOOR_SITTERS:
		var npc := hold_deck.get_node(sitter) as Npc
		var plan: Dictionary = FLOOR_SITTERS[sitter]
		# Out of the bunk first, or it would see them sit up and put them
		# at its exit.
		(hold_deck.get_node(plan.bunk) as BunkBed).let_out(npc)
		npc.position = plan.spot
		npc.sit_on_floor(plan.facing)

func _sariah() -> Npc:
	return _lower().get_node("SleepingSariah") as Npc

func _upper() -> Node:
	return world.get_node("Chapters/ShipAtSea/Ship/Decks/Upper")

# Not awaited, so the story goes on while they hold: the timer calls straight
# into each person instead. Pausing (the menu) pauses it too.
func _wander_after_hold() -> void:
	var deck := _upper()
	var tree: SceneTree = world.get_tree()
	for wanderer in DECK_WANDER:
		var npc := deck.get_node_or_null(wanderer) as Npc
		if npc == null:
			continue
		var plan: Dictionary = DECK_WANDER[wanderer]
		var timer: SceneTreeTimer = tree.create_timer(plan.hold, false)
		timer.timeout.connect(npc.set.bind("facing", ""))
		timer.timeout.connect(npc.set_habit.bind(Meander.new(plan.radius)))
		if wanderer in LOOK_OUT:
			tree.create_timer(TALK_SECONDS, false).timeout.connect(npc.set.bind("facing", "up"))
