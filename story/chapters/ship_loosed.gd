extends ShipChapter

# The fourth day of the storm, on the ShipAtSea Set. "Days later..." on
# black, then Nephi still bound at the mast, the deck strewn with fruit,
# loose ropes and puddles. As 1 Nephi 18:15 tells it, Laman and Lemuel come
# from the helm and loose his bands; his wrists are red and sore. He folds
# his arms and prays (18:16), and the player has him again.
#
# He goes below to his family (quest). His wife, waiting at the foot of the
# stairs, runs to him and holds him, then tells him the babies will not sleep
# and his mother and father are very sick, and goes back to the cribs. He
# sees Lehi, then Sariah, both lying sick in their bunks side by side, and
# goes up to the Liahona. There he prays, holding the pray button: as the
# prayer rises the rain eases, the sea settles and the Liahona's brass comes
# back to life, and when it is answered the storm passes, the sky clears and
# the swaying stops. Ishmael's son steps aside from the helm and Nephi steers
# back onto the course (the steer board), and they sail again toward the
# promised land (18:22). It fades out into ship_tidy.

const FOURTH_DAY := 9.0
# Once the storm has passed, the morning brightens to this hour.
const CLEARED := 11.0
const CLEAR_SECONDS := 6.0

# The camera, on the ship (its pixels), while Laman and Lemuel loose him.
const LOOSING_VIEW := Vector2(360, 150)

# On deck: Ishmael's elder son at the helm, Laman and Lemuel beside him,
# where ship_storm left them. They come round by the stern steps to stand
# before Nephi at the mast.
const HELMSMAN := "ishmael_son_1"
const HELM_SPOT := Vector2(520, 96)
const LAMAN_HELM := Vector2(484, 124)
const LEMUEL_HELM := Vector2(478, 150)
# They stand either side of him, so he shows between them, and once the
# cords are off they step back from him (STEP_BACK).
const LAMAN_WAY: Array[Vector2] = [Vector2(420, 178), Vector2(292, 172)]
const LEMUEL_WAY: Array[Vector2] = [Vector2(420, 168), Vector2(348, 172)]
const LAMAN_STEP_BACK := Vector2(282, 192)
const LEMUEL_STEP_BACK := Vector2(358, 192)
const LOOSING_SPEED := 2.5
const LOOSEN_SECONDS := 1.5

# Seconds he prays at the mast while 18:16 is read.
const MAST_PRAYER_SECONDS := 5.0

# In the hold (the Ship's pixels): his wife waits near the foot of the
# stairs. He is walked the last step off them, and she comes to him and
# stands close, holding him, for HUG_SECONDS, then goes back to the cribs
# along the north side of the hold.
const WIFE_WAITS := Vector2(124, 150)
const NEPHI_OFF_STAIRS := Vector2(160, 160)
const HUG_FROM := Vector2(-9, -1)
const WIFE_RUN_SPEED := 7.0
const HUG_SECONDS := 2.0
const WIFE_HOME: Array[Vector2] = [Vector2(150, 122), Vector2(440, 122)]

# Where Nephi stands to see each parent (the Ship's pixels): in front of
# their berth. Lehi lies in BunkNorth4 and Sariah beside him in BunkNorth5.
const LEHI_AREA := Rect2(324, 108, 48, 22)
const SARIAH_AREA := Rect2(388, 108, 48, 22)

# Up at the stern: just right of the Liahona, where he prays, on the helm's
# side of it.
const LIAHONA_AREA := Rect2(508, 112, 32, 32)
const PRAYER_SECONDS := 4.0
# How far the storm eases while he holds the prayer; the rest goes once it
# is answered.
const PRAYED_RAIN := 0.3
const PRAYED_SEA := 0.4
const PRAYED_FOG := 0.08
# The Liahona glows as it comes back to life, then settles.
const LIAHONA_GLOW := Color(1.6, 1.45, 1.1)

# At the helm: where Ishmael's son steps aside to while Nephi steers, and
# where Nephi steps back to after.
const HELMSMAN_ASIDE := Vector2(548, 124)
const NEPHI_AFTER_STEERING := Vector2(530, 134)
const SQUARE_UP_SECONDS := 2.0

func on_deck() -> Dictionary:
	return {
		HELMSMAN: {"deck": UPPER, "at": HELM_SPOT, "facing": "left", "habit": Tend.new("left")},
		"laman": {"deck": UPPER, "at": LAMAN_HELM, "facing": "right"},
		"lemuel": {"deck": UPPER, "at": LEMUEL_HELM, "facing": "right"},
	}

func everyone() -> Dictionary:
	var plan := storm_hold()
	plan.merge(on_deck(), true)
	plan["ishmael_daughter_5"] = {"deck": LOWER, "at": WIFE_WAITS, "facing": "right"}
	return plan

func _init() -> void:
	id = "ship_loosed"
	title = "Loosed"
	starts_after = "ship_storm"
	ends_on = END_ON_CUTSCENE
	set_id = "ship_at_sea"

func setup(w):
	super(w)
	disablePlayerControls()
	await setTimeOfDay(FOURTH_DAY, 0.0)
	set_lanterns_lit(false)
	storm_at_once()
	stage(everyone())
	bind_nephi()
	SoreWrists.clear_from(getPlayer())
	storm_mess().strew(true, true, true)
	world.music.stop()
	startCutsceneAt(on_ship(LOOSING_VIEW) / 32.0, false, false)

func play():
	await showCaption("days_later", 2.5)
	await screenFade().fade_in()
	await delay(1.5)

	# They come to him and loose his bands.
	var laman := person("laman")
	var lemuel := person("lemuel")
	await frameCutsceneBesideScroll(on_ship(LOOSING_VIEW))
	await showScroll("1_nephi_18_15_loosed")
	walk_route(laman, LAMAN_WAY, "right", LOOSING_SPEED)
	walk_route(lemuel, LEMUEL_WAY, "left", LOOSING_SPEED)
	await waitForScrollVoice()
	await delay(9.0)
	await settle({laman: [LAMAN_WAY[-1], "right"], lemuel: [LEMUEL_WAY[-1], "left"]})
	await hideScroll()
	await slideCutsceneCamera(on_ship(LOOSING_VIEW))

	var bonds := getPlayer().get_node_or_null("MastBonds") as MastBonds
	for brother in [laman, lemuel]:
		brother.working = true
	if bonds:
		await bonds.loosen(LOOSEN_SECONDS)
	for brother in [laman, lemuel]:
		brother.working = false
	walk_route(laman, [LAMAN_STEP_BACK], "up", 1.5)
	walk_route(lemuel, [LEMUEL_STEP_BACK], "up", 1.5)
	await SoreWrists.show_on(getPlayer()).redden()
	await delay(1.0)

	# He prays.
	await startPraying()
	await frameCutsceneBesideScroll(on_ship(LOOSING_VIEW))
	await showScroll("1_nephi_18_16")
	await waitForScrollVoice()
	await delay(MAST_PRAYER_SECONDS)
	await hideScroll()
	stopPraying()
	# Back to Nephi's own camera, from wherever this one is.
	await slideCutsceneCamera(getPlayer().global_position, 0.8)
	await endCutscene(false, false)
	# Laman and Lemuel go back to the helm.
	walk_route(laman, [LAMAN_STEP_BACK, LAMAN_WAY[0], LAMAN_HELM], "right")
	walk_route(lemuel, [LEMUEL_STEP_BACK, LEMUEL_WAY[0], LEMUEL_HELM], "right")

	# Down to his family.
	world.setQuest("quest_check_on_family")
	enablePlayerControls()
	var player = getPlayer()
	var goal := setGuidance(func() -> Vector2: return on_ship(STAIR_TOP))
	while player.deck != LOWER:
		await nextFrame()
	clearGuidance(goal)
	disablePlayerControls()
	world.setQuest("")
	await walkPlayerTo(lower().to_global(NEPHI_OFF_STAIRS) / 32.0, "left")
	await _wife_runs_to_him()

	# Lehi, then Sariah.
	var lehi := person("lehi")
	var sariah := person("sariah")
	world.setQuest("quest_check_on_lehi")
	enablePlayerControls()
	await waitForPlayerInArea(LOWER, LEHI_AREA)
	disablePlayerControls()
	player.facing = "up"
	await show_dialogue("loosed_lehi")

	world.setQuest("quest_check_on_sariah")
	enablePlayerControls()
	await waitForPlayerInArea(LOWER, SARIAH_AREA)
	disablePlayerControls()
	player.facing = "up"
	await show_dialogue("loosed_sariah")

	# Up to the Liahona, to pray.
	world.setQuest("quest_check_liahona")
	enablePlayerControls()
	await waitForPlayerInArea(UPPER, LIAHONA_AREA)
	disablePlayerControls()
	faceToward(player, liahona())
	world.setQuest("quest_pray_at_liahona")
	enablePlayerControls()
	await waitForHeldPrayer(PRAYER_SECONDS, _storm_eases)
	# Answered: he stays at prayer while the storm passes.
	disablePlayerControls()
	world.setQuest("")
	await startPraying()
	await _storm_passes()
	stopPraying()

	# The helm.
	var helmsman := person(HELMSMAN)
	world.setQuest("quest_steer_again")
	await delay(1.0)
	helmsman.set_habit(null)
	helmsman.go_to(HELMSMAN_ASIDE / 32.0, WALK_SPEED).then_face("left")
	await walkPlayerTo(on_ship(HELM_SPOT) / 32.0, "left")
	world.setQuest("")
	resetActivity("steer")
	await doActivity("steer", "left")
	# Exactly on course, which keeps the pixel art crisp.
	setShipHeading(0.0, SQUARE_UP_SECONDS)

	await frameBesideScroll([getPlayer()])
	await showScroll("1_nephi_18_22")
	await waitForScrollVoice()
	await delay(6.0)
	await hideScroll()
	await recenterCamera()

	await walkPlayerTo(on_ship(NEPHI_AFTER_STEERING) / 32.0, "up")
	await walk_route(helmsman, [HELM_SPOT], "left")
	helmsman.set_habit(Tend.new("left"))
	await delay(1.5)
	await fade_out_and_hold()

# His wife comes to him from near the foot of the stairs and holds him
# close, through him rather than bumping, then tells him how things are below
# and goes back to the babies.
func _wife_runs_to_him() -> void:
	var wife := person("ishmael_daughter_5")
	var player = getPlayer()
	faceEachOther(player, wife)
	await show_dialogue("loosed_wife_free")
	wife.pass_through()
	var close: Vector2 = lower().to_local(player.global_position) + HUG_FROM
	await walk_route(wife, [close], "right", WIFE_RUN_SPEED)
	player.facing = "left"
	await delay(HUG_SECONDS)
	await show_dialogue("loosed_wife_babies")
	wife.end_pass_through_when_clear()
	_wife_back_to_the_babies(wife)

func _wife_back_to_the_babies(wife: Npc) -> void:
	var home: Vector2 = TENDING["ishmael_daughter_5"]
	await walk_route(wife, WIFE_HOME + [home], "up")
	wife.set_habit(tending("ishmael_daughter_5").habit)

# While he holds the prayer: the storm eases with it, and the Liahona's brass
# brightens. p runs from 0 to 1.
func _storm_eases(p: float) -> void:
	world.rain.intensity = lerpf(STORM_RAIN, PRAYED_RAIN, p)
	world.fog.density = lerpf(STORM_FOG, PRAYED_FOG, p)
	ship().sea = lerpf(1.0, PRAYED_SEA, p)
	liahona().modulate = LIAHONA_DEAD.lerp(Color.WHITE, p)

# The prayer is answered: the Liahona glows and works again, the wind and
# rain die away, the fog lifts, the sea calms and the sky brightens. The
# babies settle and the timbers quiet.
func _storm_passes() -> void:
	var glow: Tween = world.create_tween()
	glow.tween_property(liahona(), "modulate", LIAHONA_GLOW, 0.6)
	glow.tween_property(liahona(), "modulate", Color.WHITE, 1.6)
	stopLightning()
	setRainWind(0.0)
	rainStops(CLEAR_SECONDS)
	fogLifts(CLEAR_SECONDS)
	seaCalms(CLEAR_SECONDS + 2.0)
	set_creaking(CREAK_DB_CALM, CLEAR_SECONDS)
	bassinets().fuss_every = BABY_FUSS_RARELY
	await setTimeOfDay(CLEARED, CLEAR_SECONDS)
	await delay(1.0)
