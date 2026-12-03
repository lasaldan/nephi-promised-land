extends ShipChapter

# The first day ashore, unloading (1 Nephi 18:23, "and we went forth upon the
# land, and did pitch our tents"). It fades in from land_find_camp's black on
# the beach by the gangplank, that afternoon, the family already busy:
# the men and their wives (CARRIERS) back and forth between the ship and the
# camp clearing, a sack on every back (the Carry habit), up the plank to a
# heap of sacks on the deck and across the land to a growing heap at the
# clearing. Lehi sees them in at the camp, Sariah and Ishmael's wife sit by
# the clearing, three of the women sort the sacks there and the boys play.
#
# Nephi helps: a sack from the deck's heap to the camp's, twice (TRIPS). As he
# takes the second one, out of sight of the camp, the tents go up (the
# PromisedLand's Camp stage, with the fire pit) and the evening comes on.
# Back at the camp with it, everyone leaves off carrying and sits round the
# fire pit, and Lehi asks him to light the fire. He fetches his fire stones
# from the crate in the hold, and night falls on the way back (NIGHT_SECONDS).
# He lights the fire, takes his place in the ring, Lehi speaks, they pray,
# and it fades out on the fire and the crickets, for land_planting's morning.
#
# It plays on the ShipAtSea Set beside the PromisedLand, like land_arrival
# and land_planting, the ship moored off the beach. The heaps of sacks are
# the chapter's own (SackPile), made in setup and freed at the end.

const Arrival := preload("res://story/chapters/land_arrival.gd")

# The Settlement stages (world/promised_land/settlement.gd): the land as they
# found it, then the tents pitched round the fire pit.
const UNTOUCHED_STAGE := 0
const CAMP_STAGE := 1

# The time of day (hours, DayNight): the afternoon it opens on; the evening
# that comes on, over EVENING_SECONDS, from the moment the tents go up; and
# the night that falls, over NIGHT_SECONDS, from the moment Nephi has his
# fire stones.
const AFTERNOON := 15.5
const EVENING := 18.75
const EVENING_SECONDS := 45.0
const NIGHT_SECONDS := 30.0

# Sacks Nephi carries.
const TRIPS := 2

# The heap on the deck (the Ship's pixels, its front middle), west of the
# head of the plank, clear of the way from the plank to the stairs; and where
# the helpers stand to take a sack from it, between it and the plank.
const DECK_PILE := Vector2(156, 104)
const DECK_PILE_SACKS := 9
const ABOARD := Vector2(188, 112)
# The camp's heap (the PromisedLand's pixels), just north of the clearing,
# behind the fire pit as the camera sees it and clear of the tents, and the
# sacks already in it when the chapter opens.
const CAMP_PILE := Vector2(872, -1252)
const CAMP_PILE_SACKS := 3

# Who carries, and who of them starts with a sack at the foot of the plank
# (just come off the ship) rather than at the camp, so the way is busy from
# the first. Each sets off CARRY_STAGGER seconds after the one before.
const CARRIERS: Array[String] = ["sam", "zoram", "laman", "lemuel", "ishmael_son_1", "ishmael_son_2",
	"ishmael_daughter_5", "ishmael_daughter_3", "ishmael_daughter_1", "sister_1"]
const START_ASHORE: Array[String] = ["sam", "laman", "ishmael_son_1", "ishmael_daughter_5", "sister_1"]
const CARRY_STAGGER := 2.5

# Everyone else, at the camp (the PromisedLand's tiles): [tile, facing,
# what], what being a Station action or "meander".
const AT_CAMP := {
	"lehi": [Vector2(25.4, -38.6), "right", "stand"],
	"sariah": [Vector2(25.9, -36.6), "right", "sit_lean"],
	"ishmael_wife": [Vector2(26.2, -35.6), "right", "sit_lean"],
	"ishmael_daughter_2": [Vector2(26.4, -38.2), "up", "work"],
	"ishmael_daughter_4": [Vector2(28.4, -38.1), "up", "work"],
	"sister_2": [Vector2(29.6, -38.9), "left", "work"],
	"jacob": [Vector2(27.0, -34.0), "down", "meander"],
	"joseph": [Vector2(28.4, -34.4), "down", "meander"],
}
const MEANDER_TILES := 1.5

# Nephi at the start (the PromisedLand's pixels): on the sand beside the foot
# of the plank, where land_find_camp left him with Lehi.
const NEPHI_START := Vector2(430, -40)

# Round the fire pit, two rings (pixels from its middle, as an ellipse:
# across, then up and down), the nearer for the elders and Nephi, the farther
# for the rest. Nephi's place is the nearest ring's south point, facing up
# at the fire with his back to the camera's south.
const NEAR_RING := Vector2(52, 38)
const FAR_RING := Vector2(84, 62)
# Lehi at the north, facing the camera; the boys, who stand (their sheets
# cannot sit), to the east, clear of the flames.
const NEAR_RING_ORDER: Array[String] = ["", "ishmael_daughter_5", "sariah", "ishmael_wife", "lehi",
	"sam", "jacob", "joseph", "ishmael_daughter_3"]
const FAR_RING_ORDER: Array[String] = ["zoram", "ishmael_daughter_1", "sister_1", "laman", "lemuel",
	"ishmael_son_1", "ishmael_daughter_2", "ishmael_son_2", "ishmael_daughter_4", "sister_2"]
# The longest everyone may take to reach the fire once it is lit.
const GATHER_SECONDS_MOST := 25.0

# Seconds they pray with hands folded before it fades, the seconds the
# crackle takes to die away into the crickets, and the seconds of crickets on
# the black before the chapter ends.
const PRAYER_SECONDS := 4.0
const HUSH_SECONDS := 4.0
const CRICKETS_SECONDS := 4.0

var _deck_pile: SackPile
var _camp_pile: SackPile
var _jobs := {}

func _init() -> void:
	id = "land_camp"
	title = "Pitch Our Tents"
	starts_after = "land_find_camp"
	ends_on = END_ON_CUTSCENE
	set_id = "ship_at_sea"

func setup(w):
	super(w)
	disablePlayerControls()
	await setTimeOfDay(AFTERNOON, 0.0)
	set_lanterns_lit(false)
	calm_at_once()
	storm_mess().clear()
	SoreWrists.clear_from(getPlayer())
	world.music.stop()

	# The land, untouched yet, and the ship moored off its beach as
	# land_arrival left it.
	land().activate()
	Settlement.of(land()).show_stage(UNTOUCHED_STAGE)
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

	takeTool()
	world.player.empty_inventory(false)
	setPickupList()
	fire_stones().put_back()
	fire_stones().collectable = false
	var pit := firepit()
	pit.lit = false
	pit.lightable = false

	_deck_pile = SackPile.make(DECK_PILE_SACKS, SackPile.GIVES, true)
	upper().add_child(_deck_pile)
	_deck_pile.position = DECK_PILE
	_camp_pile = SackPile.make(CAMP_PILE_SACKS, SackPile.TAKES)
	land_set().add_child(_camp_pile)
	_camp_pile.position = CAMP_PILE

	_jobs.clear()
	var turn := 0
	for cast_name in CARRIERS:
		_start_carrying(cast_name, turn * CARRY_STAGGER)
		turn += 1
	for cast_name in AT_CAMP:
		_place_at_camp(cast_name)

	var player := getPlayer()
	player.global_position = land().to_global(NEPHI_START)
	player.facing = "down"
	player.visible = true
	(world.player.get_node("Camera") as Camera2D).reset_smoothing()

func play():
	screenFade().fade_in()
	await delay(1.0)
	showHud()
	enablePlayerControls()

	# Two sacks from the ship to the camp. The tents go up while he is
	# aboard for the second, out of sight of the camp.
	for trip in TRIPS:
		world.setQuest("quest_sack_from_ship")
		var goal := setGuidance(_deck_pile)
		await _deck_pile.taken
		clearGuidance(goal)
		if trip == TRIPS - 1:
			_pitch_tents()
		world.setQuest("quest_sack_to_camp")
		goal = setGuidance(_camp_pile)
		await _camp_pile.received
		clearGuidance(goal)
	world.setQuest("")
	_deck_pile.available = false

	# Everyone leaves off carrying and sits round the fire pit, and Lehi asks
	# Nephi to light it.
	_everyone_to_the_fire()
	disablePlayerControls()
	var lehi := person("lehi")
	faceEachOther(getPlayer(), lehi)
	await show_dialogue("camp_light_fire")
	lehi.release()

	await _fetch_fire_stones()
	await _light_the_fire()

	# His place in the ring, Lehi's words, and the prayer.
	disablePlayerControls()
	world.setQuest("")
	await walkPlayerTo(world.to_local(_ring_spot(NEAR_RING, 0, NEAR_RING_ORDER.size())) / 32.0, "up")
	await _settle_round_the_fire()
	await delay(0.5)
	await show_dialogue("camp_family_prayer")
	for cast_name in PEOPLE:
		var npc := person(cast_name)
		if npc:
			npc.set_habit(null)
			npc.hold()
			npc.face_toward(firepit())
			npc.fold_hands()
	await startPraying()
	await delay(PRAYER_SECONDS)

	# To sleep: the fire dies down into the crickets on the black.
	firepit().hush(HUSH_SECONDS)
	await fade_out_and_hold()
	await delay(CRICKETS_SECONDS)
	stopPraying()

func end():
	for pile in [_deck_pile, _camp_pile]:
		if is_instance_valid(pile):
			pile.queue_free()
	_deck_pile = null
	_camp_pile = null
	super()

# --- Unloading ---

func _start_carrying(cast_name: String, wait: float) -> void:
	var npc := person(cast_name)
	if npc == null:
		return
	out_of_bed(npc)
	to_world(npc)
	npc.reappear()
	npc.release()
	npc.set_habit(null)
	npc.order_walks_navigate = true
	var ashore := cast_name in START_ASHORE
	var start: Vector2 = _plank_foot() + Vector2(randf_range(-24.0, 24.0), randf_range(-28.0, -12.0)) \
			if ashore else _camp_pile.spot_for_helper()
	npc.global_position = start
	npc.facing = "up" if ashore else "down"
	var job := Carry.new(_deck_pile, _camp_pile, _plank_foot(), _plank_head(), upper().to_global(ABOARD), ashore, wait)
	_jobs[npc] = job
	npc.set_habit(job)

func _place_at_camp(cast_name: String) -> void:
	var npc := person(cast_name)
	if npc == null:
		return
	out_of_bed(npc)
	to_world(npc)
	npc.reappear()
	npc.release()
	npc.set_habit(null)
	var place: Array = AT_CAMP[cast_name]
	var tile := land_tile(place[0])
	npc.position = tile * 32
	npc.facing = place[1]
	npc.order_walks_navigate = true
	if place[2] == "meander":
		npc.set_habit(Meander.new(MEANDER_TILES, tile))
	else:
		npc.set_habit(Station.new(tile, place[1], place[2]))

# The tents go up round the fire pit, and the evening comes on.
func _pitch_tents() -> void:
	Settlement.of(land()).show_stage(CAMP_STAGE)
	WorldNavigation.rebuild_soon(world)
	setTimeOfDay(EVENING, EVENING_SECONDS)

# --- The fire ---

# The carriers come in (any with a sack sets it down first), and everyone
# takes their place round the fire pit, sitting.
func _everyone_to_the_fire() -> void:
	for npc: Npc in _jobs:
		var job: Carry = _jobs[npc]
		job.finished.connect(func() -> void: _to_the_fire.call_deferred(npc), CONNECT_ONE_SHOT)
		job.finish()
	for cast_name in AT_CAMP:
		_to_the_fire(person(cast_name))

func _to_the_fire(npc: Npc) -> void:
	if npc == null:
		return
	var place := _place_round_the_fire(npc)
	if place.is_empty():
		return
	npc.set_habit(Station.new(world.to_local(place[0]) / 32.0, place[1], Npc.SIT_FLOOR))

# [world pixels, facing] for a member of the family round the fire, or [].
func _place_round_the_fire(npc: Npc) -> Array:
	var cast_name := Cast.name_of(npc)
	var ring := NEAR_RING
	var order := NEAR_RING_ORDER
	var i := order.find(cast_name)
	if i < 0:
		ring = FAR_RING
		order = FAR_RING_ORDER
		i = order.find(cast_name)
	if i < 0:
		return []
	var spot := _ring_spot(ring, i, order.size(), ring == FAR_RING)
	return [spot, Npc.facing_for(firepit().global_position - spot)]

# The i-th of count places round the fire pit, in world pixels, from the
# south going clockwise. The far ring's are half a step round from the
# near ring's, so nobody sits right behind anyone.
func _ring_spot(ring: Vector2, i: int, count: int, offset := false) -> Vector2:
	var angle := PI / 2.0 + TAU * (i + (0.5 if offset else 0.0)) / count
	return firepit().global_position + Vector2(cos(angle) * ring.x, sin(angle) * ring.y)

# The fire stones from their crate in the hold. Night falls on the way back.
func _fetch_fire_stones() -> void:
	world.setQuest("quest_get_fire_stones")
	var stones := fire_stones()
	stones.collectable = true
	setPickupList(stones.item.name)
	setPickupLimit(1)
	enablePlayerControls()
	await waitForItemAdded(stones.item.name)
	setPickupList()
	setTimeOfDay(DayNight.NIGHT, NIGHT_SECONDS)

func _light_the_fire() -> void:
	world.setQuest("quest_light_fire")
	var pit := firepit()
	pit.lightable = true
	var goal := setGuidance(pit)
	await pit.lit_up
	clearGuidance(goal)
	pit.lightable = false
	emptyBackpack()

# Everyone in their place round the fire, for at most GATHER_SECONDS_MOST,
# then anyone still on the way put there.
func _settle_round_the_fire() -> void:
	var waited := 0.0
	while waited < GATHER_SECONDS_MOST and _still_gathering():
		await nextFrame()
		waited += world.get_physics_process_delta_time()
	for cast_name in PEOPLE:
		var npc := person(cast_name)
		if npc == null:
			continue
		var place := _place_round_the_fire(npc)
		if place.is_empty():
			continue
		if npc.global_position.distance_to(place[0]) > 6.0:
			npc.set_habit(null)
			npc.global_position = place[0]
			npc.set_habit(Station.new(world.to_local(place[0]) / 32.0, place[1], Npc.SIT_FLOOR))

func _still_gathering() -> bool:
	for cast_name in PEOPLE:
		var npc := person(cast_name)
		if npc == null:
			continue
		var place := _place_round_the_fire(npc)
		if not place.is_empty() and npc.global_position.distance_to(place[0]) > 6.0:
			return true
	return false

# --- Finding things ---

func land() -> ChapterContent:
	return world.get_node("Chapters/PromisedLand") as ChapterContent

func land_set() -> Node2D:
	return land().get_node("Set") as Node2D

func firepit() -> Firepit:
	return land().get_prop("Firepit") as Firepit

# A spot in the PromisedLand's tiles as tiles in the world, where everyone
# ashore stands (for habits and go_to()).
func land_tile(tile: Vector2) -> Vector2:
	return world.to_local(land().to_global(tile * 32)) / 32.0

func _plank_foot() -> Vector2:
	return upper().to_global(Arrival.PLANK_FOOT)

func _plank_head() -> Vector2:
	return upper().to_global(Arrival.PLANK_HEAD)
