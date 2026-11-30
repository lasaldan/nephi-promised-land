extends ShipChapter

# The same day, below decks, on the ShipAtSea Set. The music and dancing go on
# overhead. Nephi's wife and Sam's wife tend the babies, who will not settle,
# and she asks Nephi to do something. He goes up, and at the top of the stairs
# the cutscene takes over: he pleads with Laman and Lemuel (1 Nephi 18:10),
# Laman will not hear it, and the two of them shove him back against the
# mast and bind him (18:11). The camera draws back to take in the helm, where
# the Liahona stops (18:12) and Ishmael's elder son calls out. Laman and
# Lemuel go to him, Laman says to keep straight on, and they know not where
# to steer (18:13): the clouds close in, the rain comes and the sea rises.
# Night falls on the storm with the babies crying almost without a break and
# the ship groaning louder, and once it is dark it fades to black, into
# ship_storm.

const DAY := 10.0

# In the hold (the Ship's pixels): Nephi near the cribs, Nephi's wife and
# Sam's wife bent over them.
const NEPHI_START := Vector2(432, 150)
const TENDERS := {
	"ishmael_daughter_5": Vector2(462, 130),
	"ishmael_daughter_3": Vector2(500, 128),
}

# On deck (the Ship's pixels): the dance at the bow as ship_merriment left it.
const DANCE_MIDDLE := Vector2(96, 124)
const DANCERS := {
	"laman": [Vector2(56, 110), "right"],
	"ishmael_daughter_2": [Vector2(88, 104), "down"],
	"lemuel": [Vector2(128, 112), "left"],
	"ishmael_daughter_4": [Vector2(122, 148), "up"],
}
# The drummer sits north of the stairwell today, out of Laman's and Lemuel's
# way when they come to Nephi.
const DRUMMER := "ishmael_son_2"
const DRUM_SPOT := Vector2(150, 76)
const BEAT_SECONDS := 0.42
const HELMSMAN := "ishmael_son_1"
const HELM_SPOT := Vector2(520, 96)

# How near the top of the stairs counts as there, in tiles.
const STAIR_TOP_REACH := 0.75

# The talk, round the south side of the stairwell from its top: Nephi, and
# Laman and Lemuel come out of the dance to face him, round the crates and
# the drummer.
const NEPHI_WAY: Array[Vector2] = [Vector2(266, 172)]
const NEPHI_TALK := Vector2(236, 180)
const LAMAN_TALK := Vector2(198, 184)
const LEMUEL_TALK := Vector2(206, 166)
const LAMAN_WAY: Array[Vector2] = [Vector2(100, 114), Vector2(104, 160), Vector2(116, 184)]
const BROTHERS_SPEED := 4.5
const LEMUEL_WAY: Array[Vector2] = [Vector2(150, 124), Vector2(154, 158)]

# The shove: Nephi pushed back east along the deck facing them, then north
# against the mast, his back to it, facing down. They stand before him.
const SHOVE_EAST := Vector2(292, 182)
const SHOVE_EAST_SECONDS := 1.8
const SHOVE_NORTH_SECONDS := 0.7
# Where they keep, from him, while they push him east.
const LAMAN_SHOVING := Vector2(-26, 0)
const LEMUEL_SHOVING := Vector2(-22, -16)
const LAMAN_AT_MAST := Vector2(306, 182)
const LEMUEL_AT_MAST := Vector2(336, 182)
const BIND_SECONDS := 2.2

# The camera draws back between the mast and the helm.
const HELM_VIEW := Vector2(404, 122)
const VIEW_SECONDS := 2.0

# Laman and Lemuel go up to the helm, by the stern steps.
const LAMAN_HELM_WAY: Array[Vector2] = [Vector2(420, 168), Vector2(484, 124)]
const LEMUEL_HELM_WAY: Array[Vector2] = [Vector2(420, 178), Vector2(478, 150)]

# How long the Liahona's brass takes to go dull (LIAHONA_DEAD) as it stops.
const LIAHONA_DIM_SECONDS := 2.5

# The storm.
const STORM_RAIN_SECONDS := 8.0
const STORM_SEA_SECONDS := 10.0
const DRIVEN_BACK_SECONDS := 14.0
# Then night falls on it over NIGHTFALL_SECONDS, and once it is dark the
# picture holds for DARK_SECONDS before fading to black.
const STORM_NIGHT := 21.5
const NIGHTFALL_SECONDS := 10.0
const DARK_SECONDS := 2.0

func everyone() -> Dictionary:
	var plan := {
		HELMSMAN: {"deck": UPPER, "at": HELM_SPOT, "facing": "left", "habit": Tend.new("left")},
		DRUMMER: {"deck": UPPER, "at": DRUM_SPOT, "facing": "down",
				"habit": PlayMusic.new(PlayMusic.DRUM, "down", BEAT_SECONDS)},
		"lehi": {"bunk_edge": "BunkNorth1"},
		"ishmael_wife": {"deck": LOWER, "at": Vector2(300, 152), "facing": "right", "sit": true},
		"zoram": {"deck": LOWER, "at": Vector2(332, 152), "facing": "left", "sit": true},
		"sam": {"bunk_edge": "BunkNorth2"},
		"sariah": {"bed": "BunkNorth5", "berth": BunkBed.BOTTOM, "awake": true},
		"sister_2": {"bed": "BunkNorth5", "berth": BunkBed.TOP},
		"sister_1": {"deck": LOWER, "at": Vector2(372, 168), "facing": "left", "sit": true},
		"ishmael_daughter_1": {"bunk_edge": "BunkNorth4"},
		"jacob": {"deck": LOWER, "at": Vector2(110, 150), "facing": "right", "habit": Meander.new(4.0)},
		"joseph": {"deck": LOWER, "at": Vector2(128, 172), "facing": "left", "habit": Meander.new(4.0)},
	}
	for tender in TENDERS:
		plan[tender] = {"deck": LOWER, "at": TENDERS[tender], "facing": "up", "habit": Tend.new("up", Vector2i(2, 3), Vector2(1.0, 2.5))}
	for dancer in DANCERS:
		var spot: Array = DANCERS[dancer]
		plan[dancer] = {"deck": UPPER, "at": spot[0], "facing": spot[1], "habit": Dance.new(spot[1])}
	return plan

func _init() -> void:
	id = "ship_bound"
	title = "Bound to the Mast"
	starts_after = "ship_merriment"
	ends_on = END_ON_CUTSCENE
	set_id = "ship_at_sea"

func setup(w):
	super(w)
	disablePlayerControls()
	await setTimeOfDay(DAY, 0.0)
	set_lanterns_lit(false)
	stage(everyone())
	place_player(LOWER, NEPHI_START, "right")
	liahona().modulate = Color.WHITE
	world.music.stop()

func play():
	start_dance_music(DANCE_MIDDLE, 0.1)
	await endCutscene(false, true)
	disablePlayerControls()
	baby_cries(3.0)
	await delay(1.5)

	var wife := person("ishmael_daughter_5")
	faceEachOther(getPlayer(), wife)
	await show_dialogue("bound_wife_asks")
	wife.release()

	world.setQuest("quest_speak_with_brothers")
	enablePlayerControls()
	await waitForPlayerAtSpot(UPPER, STAIR_TOP, STAIR_TOP_REACH)
	disablePlayerControls()
	world.setQuest("")
	hideHud()

	# Round to them; the music stops and they turn to him.
	var laman := person("laman")
	var lemuel := person("lemuel")
	stop_dance_music(1.0)
	_stop_the_dance()
	walk_route(laman, LAMAN_WAY + [LAMAN_TALK], "right", BROTHERS_SPEED)
	walk_route(lemuel, LEMUEL_WAY + [LEMUEL_TALK], "right", BROTHERS_SPEED)
	await walkPlayerTo(on_ship(NEPHI_WAY[0]) / 32.0)
	await walkPlayerTo(on_ship(NEPHI_TALK) / 32.0, "left")
	await settle({laman: [LAMAN_TALK, "right"], lemuel: [LEMUEL_TALK, "right"]})
	await show_dialogue("bound_nephi_pleads")

	await frameBesideScroll([getPlayer(), laman, lemuel])
	await showScroll("1_nephi_18_10")
	await waitForScrollVoice()
	await delay(8.0)
	await hideScroll()
	await recenterCamera()
	await show_dialogue("bound_laman_refuses")

	await _shove_to_mast(laman, lemuel)
	var bonds := MastBonds.bind(getPlayer())
	for brother in [laman, lemuel]:
		brother.hold("up")
		brother.working = true
	await bonds.tighten(BIND_SECONDS)
	for brother in [laman, lemuel]:
		brother.working = false

	await frameBesideScroll([getPlayer(), laman, lemuel])
	await showScroll("1_nephi_18_11")
	await waitForScrollVoice()
	await delay(7.0)
	await hideScroll()

	# Draw back to take in the helm too.
	startCutsceneAt(world.get_node("Player/Camera").get_screen_center_position() / 32.0, false, false)
	await slideCutsceneCamera(on_ship(HELM_VIEW), VIEW_SECONDS)

	# The compass stops.
	world.create_tween().tween_property(liahona(), "modulate", LIAHONA_DEAD, LIAHONA_DIM_SECONDS)
	await showScroll("1_nephi_18_12", ScriptureScroll.Placement.BOTTOM)
	await waitForScrollVoice()
	await delay(8.0)
	await hideScroll()

	var helmsman := person(HELMSMAN)
	helmsman.set_habit(null)
	helmsman.hold("left")
	await show_dialogue("bound_liahona_stops")

	# Laman and Lemuel go up to him.
	walk_route(laman, LAMAN_HELM_WAY, "right", BROTHERS_SPEED)
	walk_route(lemuel, LEMUEL_HELM_WAY, "right", BROTHERS_SPEED)
	await settle({laman: [LAMAN_HELM_WAY[-1], "right"], lemuel: [LEMUEL_HELM_WAY[-1], "right"]})
	faceToward(helmsman, laman)
	await show_dialogue("bound_at_helm")
	helmsman.hold("left")
	helmsman.working = true

	await showScroll("1_nephi_18_13", ScriptureScroll.Placement.BOTTOM)
	await waitForScrollVoice()
	await delay(4.0)
	await hideScroll()

	# The storm.
	setRainWind(STORM_WIND)
	rainStarts(STORM_RAIN, STORM_RAIN_SECONDS)
	seaRoughens(STORM_SEA_SECONDS)
	setFog(STORM_FOG, STORM_RAIN_SECONDS)
	setShipHeading(DRIVEN_BACK_HEADING, DRIVEN_BACK_SECONDS)
	startLightning(STORM_LIGHTNING_EVERY)
	await delay(4.0)
	await lightningStrikes(0.6)
	await delay(2.0)
	await showScroll("1_nephi_18_13_storm", ScriptureScroll.Placement.BOTTOM)
	await waitForScrollVoice()
	await delay(9.0)
	await hideScroll()

	# Night falls on the storm, the babies crying all the while below and
	# the timbers groaning louder, and it goes dark.
	bassinets().fuss_every = BABY_FUSS_STORM
	baby_cries(4.0)
	set_creaking(CREAK_DB_STORM, NIGHTFALL_SECONDS)
	await setTimeOfDay(STORM_NIGHT, NIGHTFALL_SECONDS)
	await delay(DARK_SECONDS)
	await fade_out_and_hold()

# The dance stops and they all turn to Nephi.
func _stop_the_dance() -> void:
	for dancer in DANCERS:
		var npc := person(dancer)
		npc.set_habit(null)
		faceToward(npc, getPlayer())
	var music := person(DRUMMER).habit as PlayMusic
	if music:
		music.playing = false

# Laman and Lemuel push Nephi back along the deck and up against the mast:
# he slides back facing them, stumbling more than walking, while they step
# after him.
func _shove_to_mast(laman: Npc, lemuel: Npc) -> void:
	var start: Vector2 = upper().to_local(getPlayer().global_position)
	_step_after(laman, SHOVE_EAST + LAMAN_SHOVING, SHOVE_EAST_SECONDS, "right")
	_step_after(lemuel, SHOVE_EAST + LEMUEL_SHOVING, SHOVE_EAST_SECONDS, "right")
	await _slide_player(start, SHOVE_EAST, "left", SHOVE_EAST_SECONDS)
	_step_after(laman, LAMAN_AT_MAST, SHOVE_NORTH_SECONDS + 0.3, "up")
	_step_after(lemuel, LEMUEL_AT_MAST, SHOVE_NORTH_SECONDS + 0.3, "up")
	await _slide_player(SHOVE_EAST, MAST_SPOT, "down", SHOVE_NORTH_SECONDS)
	await settle({laman: [LAMAN_AT_MAST, "up"], lemuel: [LEMUEL_AT_MAST, "up"]}, 3.0)

# A brother keeps up with Nephi as he is pushed: to spot (the Ship's pixels)
# in about seconds, put there if anything stops him.
func _step_after(npc: Npc, spot: Vector2, seconds: float, face: String) -> void:
	var speed := maxf(1.0, npc.position.distance_to(spot) / seconds / Npc.SPEED)
	await walk_route(npc, [spot], face, speed)


# Nephi moved from one spot on the ship to another (its pixels) over seconds,
# held facing one way the whole time, so he goes backward.
func _slide_player(from: Vector2, to: Vector2, face: String, seconds: float) -> void:
	var player = getPlayer()
	player.facing = face
	# In physics frames, as the deck carries him, so the two agree.
	var tween: Tween = world.create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT) \
			.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_method(func(t: float) -> void: player.global_position = on_ship(from.lerp(to, t)), 0.0, 1.0, seconds)
	await tween.finished
