extends ShipChapter

# Night at sea, on the ShipAtSea Set, shot through the cutscene camera with
# Nephi asleep below (the player is out of sight). In the dark, before
# anything shows, drum and lyre start up. Then the bow fades in: Laman,
# Lemuel and their wives dancing in the lamplight, one of Ishmael's sons
# playing a lyre on his lap and the other a drum. Sam comes up the stairs as a
# baby cries below and asks them to be quieter; Laman and Lemuel send him back
# down, and the music starts again. "Many days and sleepless nights later..."
# it is day, and they are dancing still, with Ishmael's elder son at the helm,
# while 1 Nephi 18:9 tells it.

const NIGHT := 23.0
const DAY := 10.0

# Seconds of black with only the music before the bow fades in, and of
# dancing before Sam comes up.
const BLACK_SECONDS := 3.5
const WATCH_SECONDS := 6.0

# The dancers and the players at the bow (the Ship's pixels), facing the
# middle of the dance. The dancers fill the gap between the crates and the
# stairwell; the lyre player sits out at the prow, the drummer by the
# stairwell's corner.
const DANCE_MIDDLE := Vector2(96, 124)
const DANCERS := {
	"laman": [Vector2(56, 110), "right"],
	"ishmael_daughter_2": [Vector2(88, 104), "down"],
	"lemuel": [Vector2(128, 112), "left"],
	"ishmael_daughter_4": [Vector2(122, 148), "up"],
}
const LYRE_PLAYER := "ishmael_son_1"
const LYRE_SPOT := Vector2(-16, 110)
const DRUMMER := "ishmael_son_2"
const DRUM_SPOT := Vector2(144, 172)
const BEAT_SECONDS := 0.42

# The camera on the dance, in tiles, and where the music comes from.
const DANCE_CAMERA := Vector2(3.4, 4.0)

# Sam comes up the stairs and round the south side of the stairwell to them.
const SAM_WAY: Array[Vector2] = [Vector2(266, 172), Vector2(176, 178)]
const SAM_BED := "BunkNorth4"

# By day, Ishmael's elder son steers (the Ship's pixels), and the camera
# looks over to him and back.
const HELM_SPOT := Vector2(520, 96)
const HELM_VIEW := Vector2(470, 112)
const PAN_SECONDS := 2.5

# Nephi, out of sight on the upper deck while the camera watches the bow.
const NEPHI_AWAY := Vector2(420, 96)

# Asleep below while they dance: the rest of the family, Sam lying awake.
func night() -> Dictionary:
	var plan := {
		"zoram": {"deck": UPPER, "at": HELM_SPOT, "facing": "left", "habit": Tend.new("left")},
		LYRE_PLAYER: {"deck": UPPER, "at": LYRE_SPOT, "facing": "right",
				"habit": PlayMusic.new(PlayMusic.LYRE, "right", BEAT_SECONDS)},
		DRUMMER: {"deck": UPPER, "at": DRUM_SPOT, "facing": "left",
				"habit": PlayMusic.new(PlayMusic.DRUM, "left", BEAT_SECONDS)},
		"lehi": {"bed": "BunkNorth1", "berth": BunkBed.BOTTOM},
		"ishmael_wife": {"bed": "BunkNorth1", "berth": BunkBed.TOP},
		"sister_1": {"bed": "BunkNorth2", "berth": BunkBed.TOP},
		"jacob": {"bed": "BunkNorth2", "berth": BunkBed.BOTTOM},
		"ishmael_daughter_5": {"bed": "BunkNorth3", "berth": BunkBed.BOTTOM},
		"sam": {"bed": SAM_BED, "berth": BunkBed.TOP, "awake": true},
		"joseph": {"bed": "BunkNorth4", "berth": BunkBed.BOTTOM},
		"sariah": {"bed": "BunkNorth5", "berth": BunkBed.BOTTOM},
		"sister_2": {"bed": "BunkNorth5", "berth": BunkBed.TOP},
		"ishmael_daughter_1": {"bed": "BunkSouth1", "berth": BunkBed.TOP},
		"ishmael_daughter_3": {"bed": "BunkSouth5", "berth": BunkBed.TOP},
	}
	for dancer in DANCERS:
		var spot: Array = DANCERS[dancer]
		plan[dancer] = {"deck": UPPER, "at": spot[0], "facing": spot[1], "habit": Dance.new(spot[1])}
	return plan

func _init() -> void:
	id = "ship_merriment"
	title = "Dancing at Night"
	starts_after = "ship_dusk"
	ends_on = END_ON_CUTSCENE
	set_id = "ship_at_sea"

func setup(w):
	super(w)
	disablePlayerControls()
	await setTimeOfDay(NIGHT, 0.0)
	set_lanterns_lit(true)
	stage(night())
	place_player(UPPER, NEPHI_AWAY, "down")
	getPlayer().visible = false
	world.music.stop()

func play():
	start_dance_music(DANCE_MIDDLE, 2.0)
	await delay(BLACK_SECONDS)
	startCutsceneAt(DANCE_CAMERA, false, true)
	await delay(WATCH_SECONDS)

	# Sam comes up the stairs, and down in the hold a baby cries.
	var sam := person("sam")
	_cry_once_up(sam)
	await climb_up(sam, SAM_WAY.duplicate(), "left")
	stop_dance_music(1.0)
	_stop_the_dance(sam)
	await delay(0.8)
	await show_dialogue("merriment_sam_asks")

	# Back down he goes, and they start up again.
	_sam_back_to_bed(sam)
	await delay(1.5)
	_start_the_dance()
	start_dance_music(DANCE_MIDDLE, 0.5)
	while deck_of(sam) == UPPER:
		await nextFrame()
	await delay(3.0)

	await screenFade().fade_out()
	stop_dance_music(0.5)
	await showCaption("many_sleepless_nights_later", 3.0)

	# Many days later, by day, they dance on.
	await setTimeOfDay(DAY, 0.0)
	set_lanterns_lit(false)
	put_on_deck(person(LYRE_PLAYER), UPPER, HELM_SPOT, "left")
	person(LYRE_PLAYER).set_habit(Tend.new("left"))
	sit_on_floor_at(person("zoram"), LOWER, Vector2(270, 170), "left")
	_start_the_dance()
	start_dance_music(DANCE_MIDDLE, 0.5)
	await screenFade().fade_in()
	await delay(3.0)
	# Over to the helm, where Ishmael's elder son steers, and back.
	await slideCutsceneCamera(on_ship(HELM_VIEW), PAN_SECONDS)
	await delay(2.5)
	await slideCutsceneCamera(on_ship(DANCE_MIDDLE), PAN_SECONDS)
	await delay(1.0)

	await frameCutsceneBesideScroll(on_ship(DANCE_MIDDLE))
	await showScroll("1_nephi_18_9")
	await waitForScrollVoice()
	await delay(9.0)
	await updateScroll("1_nephi_18_9_rudeness")
	await waitForScrollVoice()
	await delay(7.0)
	await hideScroll()
	await delay(1.0)
	stop_dance_music(1.0)
	await fade_out_and_hold()

# Everyone dancing and playing, picked up from wherever they stand.
func _start_the_dance() -> void:
	for dancer in DANCERS:
		var npc := person(dancer)
		npc.release()
		npc.set_habit(Dance.new(DANCERS[dancer][1]))
	for player_name in [LYRE_PLAYER, DRUMMER]:
		var music := person(player_name).habit as PlayMusic
		if music:
			music.playing = true

# The music stops and they turn to whoever has come.
func _stop_the_dance(toward: Node2D) -> void:
	for dancer in DANCERS:
		var npc := person(dancer)
		npc.set_habit(null)
		faceToward(npc, toward)
	for player_name in [LYRE_PLAYER, DRUMMER]:
		var music := person(player_name).habit as PlayMusic
		if music:
			music.playing = false

func _cry_once_up(sam: Npc) -> void:
	while deck_of(sam) != UPPER:
		await nextFrame()
	baby_cries(4.0)

func _sam_back_to_bed(sam: Npc) -> void:
	await climb_down(sam, [SAM_WAY[0]])
	put_to_bed(sam, SAM_BED, BunkBed.TOP, true)
