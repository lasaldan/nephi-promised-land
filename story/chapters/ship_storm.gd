extends ShipChapter

# The storm, on the ShipAtSea Set, all through the cutscene camera. Morning
# after the night it broke: Nephi is still bound to the mast, the ship heaves,
# the babies cry below, and fruit from the crates at the bow lies scattered
# about the deck. Laman and Lemuel keep watch between him and the helm, where
# Ishmael's elder son steers.
#
# Lehi comes up the stairs and pleads with them to free Nephi; Laman will
# not, and they threaten anyone who speaks for him (1 Nephi 18:17). Lehi goes
# back down. The ship tosses. Nephi's wife comes up and pleads in her turn;
# Laman sends her below. Lemuel wonders if the storm is because of what they
# did, and Laman says they will sail on, frightened but not loosing him
# (18:13). "Days later...", the deck a mess of fruit, loose ropes and puddles,
# Ishmael's son at the helm fears they will drown and says they could untie
# Nephi. Laman will not; Lemuel is not so sure. They are about to be
# swallowed up (18:15), and the ship heaves and rolls hard as it fades out,
# into ship_loosed.

const MORNING := 7.5
const DAYS_LATER := 13.0

# The camera, on the ship (its pixels): on Nephi at the mast and the deck
# east of it in the morning, then back to take in the helm.
const MORNING_VIEW := Vector2(356, 150)
const HELM_VIEW := Vector2(420, 126)

# On deck (the Ship's pixels). Laman and Lemuel stand guard east of the mast,
# facing back toward the stairs, the way anyone coming for Nephi would come.
const HELMSMAN := "ishmael_son_1"
const HELM_SPOT := Vector2(520, 96)
# (Not on the grate, whose bars draw over anyone standing on it.)
const LAMAN_GUARD := Vector2(380, 186)
const LEMUEL_GUARD := Vector2(412, 178)

# Lehi and Nephi's wife wait in the hold at the foot of the stairs (the
# Ship's pixels) and each in turn comes up and round the south of the
# stairwell top to stand before Laman.
const LEHI_WAITS := Vector2(148, 150)
const WIFE_WAITS := Vector2(132, 178)
const PLEA_WAY: Array[Vector2] = [Vector2(266, 172)]
const PLEA_SPOT := Vector2(344, 186)
# Lehi back to his bunk, and Nephi's wife back to the cribs along the north
# side of the hold.
const LEHI_HOME: Array[Vector2] = [Vector2(164, 122), Vector2(340, 122)]
const WIFE_HOME: Array[Vector2] = [Vector2(164, 122), Vector2(440, 122)]

# Seconds the ship tosses between Lehi going down and Nephi's wife coming up.
const TOSSING_SECONDS := 5.0

# Days later, the brothers by the helm with Ishmael's son.
const LAMAN_HELM := Vector2(484, 124)
const LEMUEL_HELM := Vector2(478, 150)

# How hard the ship heaves and rolls at the last (ShipSway.amount), how fast
# it builds, and how long it goes on before the fade.
const HEAVE_AMOUNT := 2.6
const HEAVE_BUILD_SECONDS := 3.0
const HEAVE_SECONDS := 6.0

func on_deck() -> Dictionary:
	return {
		HELMSMAN: {"deck": UPPER, "at": HELM_SPOT, "facing": "left", "habit": Tend.new("left")},
		"laman": {"deck": UPPER, "at": LAMAN_GUARD, "facing": "left"},
		"lemuel": {"deck": UPPER, "at": LEMUEL_GUARD, "facing": "left"},
	}

func everyone() -> Dictionary:
	var plan := storm_hold()
	plan.merge(on_deck(), true)
	plan["lehi"] = {"deck": LOWER, "at": LEHI_WAITS, "facing": "right"}
	plan["ishmael_daughter_5"] = {"deck": LOWER, "at": WIFE_WAITS, "facing": "right"}
	return plan

func _init() -> void:
	id = "ship_storm"
	title = "The Storm"
	starts_after = "ship_bound"
	ends_on = END_ON_CUTSCENE
	set_id = "ship_at_sea"

func setup(w):
	super(w)
	disablePlayerControls()
	await setTimeOfDay(MORNING, 0.0)
	set_lanterns_lit(false)
	storm_at_once()
	stage(everyone())
	bind_nephi()
	storm_mess().strew(true, false, false)
	world.music.stop()
	startCutsceneAt(on_ship(MORNING_VIEW) / 32.0, false, false)

func play():
	await screenFade().fade_in()
	baby_cries(4.0)
	await delay(3.0)

	# Lehi comes up to plead for Nephi.
	var laman := person("laman")
	var lemuel := person("lemuel")
	var lehi := person("lehi")
	await climb_up(lehi, PLEA_WAY + [PLEA_SPOT], "right", WALK_SPEED * 0.7)
	lehi.hold("right")
	faceToward(lemuel, lehi)
	await show_dialogue("storm_lehi_pleads")

	await frameCutsceneBesideScroll(on_ship(MORNING_VIEW))
	await showScroll("1_nephi_18_17")
	await waitForScrollVoice()
	await delay(7.0)
	await hideScroll()
	slideCutsceneCamera(on_ship(MORNING_VIEW))

	# Back down he goes, and the ship tosses.
	await climb_down(lehi, PLEA_WAY.duplicate(), LEHI_HOME.duplicate())
	put_to_bed(lehi, "BunkNorth4", BunkBed.BOTTOM, true)
	laman.hold("left")
	lemuel.hold("left")
	await lightningStrikes(0.7)
	await delay(TOSSING_SECONDS)

	# Nephi's wife comes up in her turn.
	var wife := person("ishmael_daughter_5")
	await climb_up(wife, PLEA_WAY + [PLEA_SPOT], "right")
	faceToward(lemuel, wife)
	await show_dialogue("storm_wife_pleads")
	_wife_back_to_the_babies(wife)
	while deck_of(wife) == UPPER:
		await nextFrame()
	await delay(1.0)

	# The two of them, alone with it.
	faceEachOther(laman, lemuel)
	await show_dialogue("storm_brothers_afraid")
	await frameCutsceneBesideScroll(on_ship(MORNING_VIEW))
	await showScroll("1_nephi_18_13_frightened")
	await waitForScrollVoice()
	await delay(6.0)
	await hideScroll()
	await delay(1.0)

	# Days later.
	await screenFade().fade_out()
	await showCaption("days_later", 2.5)
	await setTimeOfDay(DAYS_LATER, 0.0)
	storm_mess().strew(true, true, true)
	put_on_deck(laman, UPPER, LAMAN_HELM, "right")
	put_on_deck(lemuel, UPPER, LEMUEL_HELM, "right")
	var helmsman := person(HELMSMAN)
	helmsman.set_habit(null)
	helmsman.hold("left")
	startCutsceneAt(on_ship(HELM_VIEW) / 32.0, false, false)
	await screenFade().fade_in()
	await delay(2.0)

	faceToward(helmsman, laman)
	await show_dialogue("storm_son_fears")
	helmsman.hold("left")
	helmsman.working = true
	await frameCutsceneBesideScroll(on_ship(HELM_VIEW), ScriptureScroll.Placement.BOTTOM)
	await showScroll("1_nephi_18_15_swallowed", ScriptureScroll.Placement.BOTTOM)
	await waitForScrollVoice()
	await delay(4.0)
	await hideScroll()

	# The ship heaves and rolls as never before.
	slideCutsceneCamera(on_ship(HELM_VIEW))
	await heave(HEAVE_AMOUNT, HEAVE_BUILD_SECONDS)
	baby_cries(5.0)
	await lightningStrikes(1.0)
	await delay(HEAVE_SECONDS)
	await fade_out_and_hold()
	helmsman.working = false
	ship().amount = 1.0

func _wife_back_to_the_babies(wife: Npc) -> void:
	await climb_down(wife, PLEA_WAY.duplicate(), WIFE_HOME + [TENDING["ishmael_daughter_5"]], "up")
	wife.set_habit(tending("ishmael_daughter_5").habit)
