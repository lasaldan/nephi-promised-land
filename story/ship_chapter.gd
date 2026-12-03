extends StoryChapter

class_name ShipChapter

# What the chapters at sea share. They all play on the ShipAtSea Set
# (Chapters/ShipAtSea in world.tscn): the ship, its two decks, and everyone
# aboard, placed there by hand. A chapter finds them by cast name with
# person("lehi"), whichever deck they are on now.
#
# The decks are separate: Ship/Decks/Upper and Ship/Decks/Lower, each with its own physics
# layer, z and lights (world/props/ship_stairs.gd). Nephi changes deck by
# walking the stairs; anyone else is moved with put_on_deck(), or walked up or
# down the stairs with climb_up() and climb_down(), which hand them from one
# deck to the other where the stairs change over, out of sight of whichever
# deck Nephi is not on.
#
# Every setup() places everyone, since a load or a debug start begins from
# world.tscn as it was saved, while carrying on from the chapter before finds
# them wherever that one left them. stage() does it from a table.

# Everyone aboard, by cast name, and their node's name in the Set. Most of the
# hold's people are named for how they were first placed there (asleep).
const PEOPLE := {
	"lehi": "SleepingLehi",
	"sariah": "SleepingSariah",
	"ishmael_wife": "SleepingIshmaelWife",
	"ishmael_son_1": "IshmaelSon1",
	"ishmael_son_2": "SleepingIshmaelSon2",
	"ishmael_daughter_1": "SleepingIshmaelDaughter1",
	"ishmael_daughter_2": "SleepingIshmaelDaughter2",
	"ishmael_daughter_3": "SleepingIshmaelDaughter3",
	"ishmael_daughter_4": "SleepingIshmaelDaughter4",
	"ishmael_daughter_5": "SleepingIshmaelDaughter5",
	"sister_1": "Sister1",
	"sister_2": "SleepingSister2",
	"jacob": "Jacob",
	"joseph": "Joseph",
	"sam": "Sam",
	"zoram": "Zoram",
	"laman": "Laman",
	"lemuel": "Lemuel",
}

const UPPER := ShipStairs.Deck.UPPER
const LOWER := ShipStairs.Deck.LOWER

# The stairs, in the Ship's pixels (both decks sit at its origin). They are a
# narrow channel, one person wide, climbing east and a little north. In the
# hold, people going up all pass through STAIR_FOOT, on the open floor just
# south-west of the bottom step, and climb along HOLD_STAIRS to where
# ShipStairs.threshold_x hands one deck to the other. On deck they carry on
# along DECK_STAIRS and out at the top, which opens east (STAIR_TOP). The
# points follow the middle of the channel, where a body just fits.
const STAIR_FOOT := Vector2(164, 166)
const HOLD_STAIRS: Array[Vector2] = [Vector2(176, 162), Vector2(184, 158), Vector2(196, 149.5), Vector2(206, 146.5)]
const DECK_STAIRS: Array[Vector2] = [Vector2(209, 143.5), Vector2(216, 140.5), Vector2(224, 138.5), Vector2(236, 137)]
const STAIR_TOP := Vector2(248, 146)

# The stairwell fills the middle of the hold from x 176 to 256, y 128 to 192,
# with a narrow way round it north (HOLD_NORTH_Y, along the bunks) and south
# (HOLD_SOUTH_Y). Anyone east of it goes round one of them to the foot, rather
# than straight at the stairwell's wall.
const STAIRWELL_WEST_X := 168.0
const STAIRWELL_EAST_X := 260.0
const HOLD_NORTH_Y := 122.0
const HOLD_SOUTH_Y := 200.0

# Anyone waiting for the stairs lines up behind whoever is at the foot, each
# this far further back, so they never crowd the bottom step.
const STAIR_LINE_STEP := Vector2(-16, 0)

# How fast people walk about the ship when the story sends them, as a
# multiple of Npc.SPEED.
const WALK_SPEED := 5.25

# The fire stones on the honey crate in the hold that Nephi takes up to light
# the upper lamps, and the three upper lamps, by node name.
const FIRE_STONES := "FireStones"
const LANTERNS: Array[String] = ["LanternBow", "LanternMast", "LanternHelm"]

# Music the brothers dance to, drum and lyre. Silent until the file exists;
# drop it in and it plays.
const DANCE_MUSIC_PATH := "res://audio/music/drum_and_lyre.ogg"
const DANCE_MUSIC_DB := -4.0

# The babies' cries, one picked each time a baby fusses: the first 6, 7 and
# 8 seconds of baby_first_*_seconds, each ended at a breath. The babies fuss
# now and then all through the voyage, rarely (BABY_FUSS_RARELY, seconds
# between), but often while the dancing keeps them awake (BABY_FUSS_DANCING).
const BABY_CRY_PATHS: Array[String] = ["res://audio/sfx/baby_cry_1.ogg",
	"res://audio/sfx/baby_cry_2.ogg", "res://audio/sfx/baby_cry_3.ogg"]
const BABY_FUSS_RARELY := Vector2(90, 200)
const BABY_FUSS_DANCING := Vector2(6, 14)
# Through the storm they hardly stop: another cry a moment after the last.
const BABY_FUSS_STORM := Vector2(0.5, 2.5)

# The storm (ship_bound to ship_loosed): rain and wind from the bow, a little
# fog, lightning now and then, the sea at its roughest, and the ship driven
# back off its course. Its timbers groan louder (CREAK_DB_STORM) than in
# fair weather (CREAK_DB_CALM, the Creaking zone's own volume in world.tscn).
const STORM_RAIN := 0.85
const STORM_WIND := -90.0
const STORM_FOG := 0.25
const STORM_LIGHTNING_EVERY := 9.0
const DRIVEN_BACK_HEADING := -6.0
const CREAK_DB_CALM := -12.0
const CREAK_DB_STORM := -1.0
# The Liahona's brass gone dull while it does not work.
const LIAHONA_DEAD := Color(0.55, 0.55, 0.62)

# Where Nephi is bound to the mast, his back to it, facing down (the Ship's
# pixels).
const MAST_SPOT := Vector2(320, 154)

# Feet stomping on the deck under the music: two short loops cut from
# stomping_dance.wav (a lighter one from 0:44.7, a heavier one from 2:06.9),
# a little either side of the dance, layered. Their lengths differ (6.24s and
# 5.86s), so they drift against each other and the mix rarely repeats; each
# swells and ebbs on its own between STOMP_QUIET_DB and STOMP_LOUD_DB, now one
# side of the dance louder, now the other, now both: a ruckus.
const DANCE_STOMP_PATHS: Array[String] = ["res://audio/sfx/dance_stomp_a.ogg",
	"res://audio/sfx/dance_stomp_b.ogg"]
const STOMP_SPREAD := Vector2(40, 0)
const STOMP_LOUD_DB := -6.0
const STOMP_QUIET_DB := -20.0
# Seconds each swell takes, shortest to longest.
const STOMP_SWELL_SECONDS := Vector2(1.5, 4.5)

# Now and then one of the dancers laughs out loud: four men's laughs and three
# women's, cut from men_laugh.wav and women_laugh.wav. Every LAUGH_GAP_SECONDS
# or so a laugh, never the same one twice running, a little higher or lower
# and louder or softer each time, from somewhere among the dancers; and now
# and then (LAUGH_ALONG_CHANCE) someone else laughs along.
const LAUGH_PATHS: Array[String] = ["res://audio/sfx/laugh_men_1.ogg",
	"res://audio/sfx/laugh_men_2.ogg", "res://audio/sfx/laugh_men_3.ogg",
	"res://audio/sfx/laugh_men_4.ogg", "res://audio/sfx/laugh_women_1.ogg",
	"res://audio/sfx/laugh_women_2.ogg", "res://audio/sfx/laugh_women_3.ogg"]
const LAUGH_GAP_SECONDS := Vector2(4.0, 11.0)
const LAUGH_ALONG_CHANCE := 0.35
# Seconds after the first laugh that the one laughing along joins in.
const LAUGH_ALONG_SECONDS := Vector2(0.2, 0.7)
const LAUGH_DB := Vector2(-9.0, -3.0)
const LAUGH_PITCH := Vector2(0.92, 1.08)
# How far from the middle of the dance a laugh may come from (pixels).
const LAUGH_SPREAD := Vector2(40, 24)

var _dance_music: AudioStreamPlayer2D
var _stomps: Array[AudioStreamPlayer2D] = []
var _laughs: Array[AudioStream] = []
var _last_laugh := -1
var _laughing: Array[AudioStreamPlayer2D] = []
# Bumped to start or stop the laughter: a run that sees it change ends.
var _laugh_run := 0

# Everyone aboard walks straight from point to point when the story sends
# them, not by the land's navigation (Npc.order_walks_navigate), and without
# avoidance, as those on deck already were in the Set: avoidance only moves
# someone following a navigation path, so it left them standing still.
func setup(w):
	super(w)
	for cast_name in PEOPLE:
		var npc := person(cast_name)
		npc.order_walks_navigate = false
		npc.avoidance = false
	# The babies in their cribs (land_arrival carries them ashore).
	bassinets().left_baby = true
	bassinets().right_baby = true
	give_babies_their_cry()
	bassinets().fuss_every = BABY_FUSS_RARELY
	# The gangplank stays stowed, and the rail closed, until the ship comes
	# to the land.
	plank().enabled = false
	set_gangway_open(false)
	ship().refloat()
	creaking().volume_db = CREAK_DB_CALM
	ship().amount = 1.0

# Off the ship, the babies stop fussing.
func end():
	var cribs := bassinets()
	cribs.fuss_every = Vector2.ZERO
	cribs.hush(Bassinets.LEFT)
	cribs.hush(Bassinets.RIGHT)
	super()

# --- Finding things ---

func ship() -> ShipSway:
	return world.ship

func upper() -> Node2D:
	return world.get_node("Chapters/ShipAtSea/Ship/Decks/Upper")

func lower() -> Node2D:
	return world.get_node("Chapters/ShipAtSea/Ship/Decks/Lower")

# Someone from the ship by cast name ("lehi", "ishmael_daughter_5"), on
# either deck, or ashore in the world (to_world()).
func person(cast_name: String) -> Npc:
	var node_name: String = PEOPLE.get(cast_name, cast_name.to_pascal_case())
	for place: Node in [upper(), lower(), world]:
		var found := place.get_node_or_null(node_name) as Npc
		if found:
			return found
	push_error("No one from the ship named '%s'" % cast_name)
	return null

# Below decks is the hold; anywhere else (the upper deck, or in the world) is
# not.
func deck_of(npc: Npc) -> ShipStairs.Deck:
	return LOWER if npc.get_parent() == lower() else UPPER

# Off the ship's decks and into the world, where they stand, for good once
# the ship is moored (ShipSway.moor()): back on the world's collision layer,
# as anyone ashore. put_on_deck() puts them back aboard.
func to_world(npc: Npc) -> void:
	if npc.get_parent() == world:
		return
	npc.reparent(world)
	npc.collision_layer = ShipStairs.WORLD_LAYER
	npc.collision_mask = ShipStairs.WORLD_LAYER
	npc.z_index = 0

func bunk(bunk_name: String) -> BunkBed:
	return lower().get_node(bunk_name) as BunkBed

func lantern(lantern_name: String) -> ShipLantern:
	return upper().get_node(lantern_name) as ShipLantern

func fire_stones() -> Collectable:
	return lower().get_node(FIRE_STONES) as Collectable

func bassinets() -> Bassinets:
	return lower().get_node("Bassinets") as Bassinets

func liahona() -> Node2D:
	return upper().get_node("Liahona") as Node2D

# The gangplank, run out from the north rail once they reach the land.
func plank() -> TileMapLayer:
	return upper().get_node("Plank") as TileMapLayer

# Where the gangplank crosses the hull: the Deck tile at GANGWAY_CELL. Open,
# it is the same tile's alternative GANGWAY_OPEN_ALT, drawn the same but
# without its collision (world/tilesets/master_tileset.tres), so people can
# walk out onto the plank; closed, the hull wall keeps everyone aboard.
const GANGWAY_CELL := Vector2i(6, 1)
const GANGWAY_OPEN_ALT := 1

func set_gangway_open(open: bool) -> void:
	var deck_tiles := upper().get_node("Deck") as TileMapLayer
	var source_id := deck_tiles.get_cell_source_id(GANGWAY_CELL)
	var coords := deck_tiles.get_cell_atlas_coords(GANGWAY_CELL)
	var alt := GANGWAY_OPEN_ALT if open else 0
	var source := deck_tiles.tile_set.get_source(source_id) as TileSetAtlasSource
	if source == null or not source.has_alternative_tile(coords, alt):
		push_warning("Deck %s has no alternative %d to open the gangway" % [GANGWAY_CELL, alt])
		return
	deck_tiles.set_cell(GANGWAY_CELL, source_id, coords, alt)

# What the storm strews about the upper deck (world/props/storm_mess.gd).
func storm_mess() -> StormMess:
	return upper().get_node("StormMess") as StormMess

# The groaning of the ship's timbers, heard anywhere aboard.
func creaking() -> AmbientZone:
	return ship().get_node("Decks/Creaking") as AmbientZone

# A spot on the ship (its pixels) in world pixels, as it rocks.
func on_ship(spot: Vector2) -> Vector2:
	return upper().to_global(spot)

# --- Placing people ---

# Out of any bunk, habit and pose, standing on a deck at spot (the Ship's
# pixels), held, facing that way. Their collision and lights go with the deck.
func put_on_deck(npc: Npc, deck: ShipStairs.Deck, spot: Vector2, facing := "down") -> void:
	out_of_bed(npc)
	npc.set_habit(null)
	npc.hold()
	var target := upper() if deck == UPPER else lower()
	if npc.get_parent() != target:
		npc.get_parent().remove_child(npc)
		target.add_child(npc)
	var layer := ShipStairs.DECK_UPPER_LAYER if deck == UPPER else ShipStairs.DECK_LOWER_LAYER
	npc.collision_layer = layer
	npc.collision_mask = ShipStairs.WORLD_LAYER | layer
	npc.position = spot
	npc.facing = facing
	_fade(npc, 1.0, 0.0)
	(npc.sprite as Sprite2D).rotation = 0.0

# Out of whichever bunk has them, if any, without moving them on.
func out_of_bed(npc: Npc) -> void:
	for node in lower().get_children():
		var bed := node as BunkBed
		if bed and bed.has(npc):
			bed.let_out(npc)

# Lays them in a bunk's berth on the lower deck, asleep, or lying awake.
func put_to_bed(npc: Npc, bunk_name: String, berth := BunkBed.BOTTOM, awake := false) -> void:
	put_on_deck(npc, LOWER, Vector2.ZERO)
	bunk(bunk_name).tuck_in(npc, berth, awake)

# Sitting on the edge of a bunk's bottom berth, facing out.
func sit_on_bunk(npc: Npc, bunk_name: String) -> void:
	put_on_deck(npc, LOWER, Vector2.ZERO)
	bunk(bunk_name).sit_on_edge(npc)

# Sitting on the floor of a deck at spot, facing that way.
func sit_on_floor_at(npc: Npc, deck: ShipStairs.Deck, spot: Vector2, facing: String) -> void:
	put_on_deck(npc, deck, spot, facing)
	npc.sit_on_floor(facing)

# Everyone from a table, cast name to a plan:
#   {"deck": UPPER, "at": Vector2(520, 96), "facing": "left", "habit": Tend.new("left")}
#   {"bed": "BunkNorth1", "berth": BunkBed.BOTTOM, "awake": false}
#   {"bunk_edge": "BunkNorth3"}
#   {"deck": LOWER, "at": Vector2(304, 150), "facing": "right", "sit": true}
# A habit is started after they are placed. Anyone not in the table is left
# where they are.
func stage(plan: Dictionary) -> void:
	# Out of bed first, everyone, so nobody is tucked into a berth that
	# someone still lies in.
	for cast_name in plan:
		out_of_bed(person(cast_name))
	for cast_name in plan:
		var npc := person(cast_name)
		var p: Dictionary = plan[cast_name]
		if p.has("bed"):
			put_to_bed(npc, p.bed, p.get("berth", BunkBed.BOTTOM), p.get("awake", false))
		elif p.has("bunk_edge"):
			sit_on_bunk(npc, p.bunk_edge)
		elif p.get("sit", false):
			sit_on_floor_at(npc, p.deck, p.at, p.get("facing", "down"))
		else:
			put_on_deck(npc, p.deck, p.at, p.get("facing", "down"))
		if p.has("habit"):
			npc.set_habit(p.habit)

# Nephi on a deck at spot (the Ship's pixels), facing that way, the camera on him.
func place_player(deck: ShipStairs.Deck, spot: Vector2, facing := "down") -> void:
	var player = getPlayer()
	player.set_deck(deck)
	player.global_position = on_ship(spot)
	player.facing = facing
	player.visible = true
	(world.player.get_node("Camera") as Camera2D).reset_smoothing()

# --- Walking about the ship ---

# Along the points in turn (the Ship's pixels, on their own deck), and held
# at the end facing that way. Anyone who catches on a rail is put on the
# point, so nobody stalls the story.
func walk_route(npc: Npc, points: Array, face := "", speed := WALK_SPEED) -> void:
	npc.set_habit(null)
	for point: Vector2 in points:
		if not await walkTo(npc, point / 32.0, speed, 1.0):
			npc.position = point
	if face != "":
		npc.hold(face)

# Wait until each of these people stands on their spot (the Ship's pixels),
# for at most seconds, then put anyone still on the way there, facing as
# given. Keyed by Npc, each an [spot, facing] pair. Nobody can stall the story.
#   await settle({laman: [Vector2(198, 184), "right"]})
func settle(places: Dictionary, seconds := 20.0) -> void:
	var waited := 0.0
	while waited < seconds and places.keys().any(func(npc: Npc) -> bool:
			return npc.is_walking() or npc.position.distance_to(places[npc][0]) > 4.0):
		await nextFrame()
		waited += world.get_physics_process_delta_time()
	for npc: Npc in places:
		var place: Array = places[npc]
		if npc.position.distance_to(place[0]) > 4.0:
			npc.position = place[0]
		npc.hold(place[1])

# From the hold up the stairs and on along the points on the upper deck.
# Anyone already on the upper deck just walks the points. In the hold they go
# round the stairwell to its foot and take their turn: single file up the
# stairs, the rest in a line back from the foot (_wait_for_stairs). They fade
# out on the last steps of one deck and in on the first of the other, so
# nobody pops in or out of the stairwell.
func climb_up(npc: Npc, points: Array, face := "", speed := WALK_SPEED) -> void:
	if deck_of(npc) == LOWER:
		out_of_bed(npc)
		await walk_route(npc, _round_the_stairwell(npc.position), "", speed)
		await _wait_for_stairs(npc, speed)
		await walk_route(npc, HOLD_STAIRS.slice(0, 2), "", speed)
		# A step up, the next can start after them.
		_stair_line.erase(npc)
		_fade(npc, 0.0, HANDOVER_FADE_SECONDS)
		await walk_route(npc, HOLD_STAIRS.slice(2), "", speed)
		put_on_deck(npc, UPPER, DECK_STAIRS[0], "right")
		npc.modulate.a = 0.0
		_fade(npc, 1.0, HANDOVER_FADE_SECONDS)
		points = DECK_STAIRS.slice(1) + [STAIR_TOP] + points
	await walk_route(npc, points, face, speed)

# Along the points on the upper deck to the stairs and down them, then on
# along the points in the hold.
func climb_down(npc: Npc, upper_points: Array, lower_points: Array = [], face := "", speed := WALK_SPEED) -> void:
	if deck_of(npc) == UPPER:
		var down_deck := DECK_STAIRS.duplicate()
		down_deck.reverse()
		await walk_route(npc, upper_points + [STAIR_TOP] + down_deck.slice(0, 2), "", speed)
		_fade(npc, 0.0, HANDOVER_FADE_SECONDS)
		await walk_route(npc, down_deck.slice(2), "", speed)
		var down_hold := HOLD_STAIRS.duplicate()
		down_hold.reverse()
		put_on_deck(npc, LOWER, down_hold[0], "left")
		npc.modulate.a = 0.0
		_fade(npc, 1.0, HANDOVER_FADE_SECONDS)
		lower_points = down_hold.slice(1) + [STAIR_FOOT] + lower_points
	await walk_route(npc, lower_points, face, speed)

# The way from a spot in the hold to the stairs' foot that keeps clear of the
# stairwell: nothing from west of it, round the north or the south of it from
# anywhere else, whichever side they are nearer.
func _round_the_stairwell(from: Vector2) -> Array:
	if from.x <= STAIRWELL_WEST_X:
		return []
	var y := HOLD_NORTH_Y if from.y < STAIR_FOOT.y else HOLD_SOUTH_Y
	var way: Array = []
	if from.x >= STAIRWELL_EAST_X:
		way.append(Vector2(STAIRWELL_EAST_X, y))
	way.append(Vector2(STAIR_FOOT.x, y))
	return way

# Who is waiting for the stairs or on them in the hold, first to go first.
var _stair_line: Array[Npc] = []

# Join the line at the stairs' foot and wait to be first in it, standing in
# place in the line and stepping up as it moves. climb_up() takes them out
# of it once they are a step up the stairs.
func _wait_for_stairs(npc: Npc, speed: float) -> void:
	_stair_line.append(npc)
	var place := -1
	while true:
		_stair_line = _stair_line.filter(func(each: Npc) -> bool: return is_instance_valid(each))
		var now := _stair_line.find(npc)
		if now != place:
			place = now
			npc.go_to((STAIR_FOOT + STAIR_LINE_STEP * place) / 32.0, speed, 1.0)
		if place == 0 and not npc.is_walking():
			return
		await nextFrame()

const HANDOVER_FADE_SECONDS := 0.4

func _fade(npc: Npc, alpha: float, seconds: float) -> void:
	if npc.has_meta("_handover_fade"):
		var running := npc.get_meta("_handover_fade") as Tween
		if running and running.is_valid():
			running.kill()
	if seconds <= 0.0:
		npc.modulate.a = alpha
		return
	var tween := npc.create_tween()
	tween.tween_property(npc, "modulate:a", alpha, seconds)
	npc.set_meta("_handover_fade", tween)

# Like waitForPlayerNear, but only on the given deck: the hold is under the
# upper deck's tiles, so standing above or below the spot does not count.
# where gives the spot in world pixels, read each frame since the ship sways
# and sails. Prayer for guidance points to it meanwhile.
func waitForPlayerOnDeck(deck: ShipStairs.Deck, where: Callable, tiles: float) -> void:
	var player := getPlayer()
	var reach := tiles * 32.0
	var guidance := setGuidance(where)
	while player.deck != deck or player.global_position.distance_to(where.call()) > reach:
		await nextFrame()
	clearGuidance(guidance)

# The same, for a spot on the ship (its pixels).
func waitForPlayerAtSpot(deck: ShipStairs.Deck, spot: Vector2, tiles: float) -> void:
	await waitForPlayerOnDeck(deck, func() -> Vector2: return on_ship(spot), tiles)

# The same, for a box on the ship (its pixels) instead of a circle: for a
# spot a circle would reach past something solid, such as Sam at the helm,
# whose circle took in the stern steps on the far side of the wheel. Checked
# in the ship's own coordinates, so it fits however the ship rolls or turns.
# Prayer points to the middle of the box.
func waitForPlayerInArea(deck: ShipStairs.Deck, area: Rect2) -> void:
	var player := getPlayer()
	var guidance := setGuidance(func() -> Vector2: return on_ship(area.get_center()))
	while player.deck != deck or not area.has_point(upper().to_local(player.global_position)):
		await nextFrame()
	clearGuidance(guidance)

# --- The cutscene camera ---

# Slide the cutscene camera so point (world pixels) sits in the middle of the
# part of the screen a scroll at placement leaves open, as frameBesideScroll()
# does with Nephi's camera.
func frameCutsceneBesideScroll(point: Vector2, placement := ScriptureScroll.Placement.RIGHT, seconds := FRAME_SLIDE_SECONDS) -> void:
	var screen: Vector2 = world.get_viewport_rect().size
	var paper := ScriptureScroll.paper_rect(placement, screen)
	var open := Rect2(Vector2.ZERO, screen)
	match placement:
		ScriptureScroll.Placement.RIGHT:
			open.size.x = paper.position.x
		ScriptureScroll.Placement.LEFT:
			open = Rect2(paper.end.x, 0, screen.x - paper.end.x, screen.y)
		ScriptureScroll.Placement.BOTTOM:
			open.size.y = paper.position.y
	await slideCutsceneCamera(point - (open.get_center() - screen / 2), seconds)

# Slide the cutscene camera's middle to a world position.
func slideCutsceneCamera(to: Vector2, seconds := FRAME_SLIDE_SECONDS) -> void:
	var camera := world.get_node("Cutscene/Camera") as Camera2D
	var tween: Tween = world.create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(camera, "position", to, seconds)
	await tween.finished

# --- The storm ---

# The storm at its height, at once, for a setup behind a black screen: rain,
# wind, fog and lightning, the roughest sea, the ship driven off course and
# groaning, the babies crying, and the Liahona dull.
func storm_at_once() -> void:
	world.rain.wind = STORM_WIND
	world.rain.intensity = STORM_RAIN
	world.rain.lightning_every = STORM_LIGHTNING_EVERY
	world.fog.density = STORM_FOG
	ship().set_sea(1.0, 0.0)
	ship().set_heading(DRIVEN_BACK_HEADING, 0.0)
	creaking().volume_db = CREAK_DB_STORM
	bassinets().fuss_every = BABY_FUSS_STORM
	liahona().modulate = LIAHONA_DEAD

# Fair weather at once: no rain, fog or lightning, a calm sea, on course.
func calm_at_once() -> void:
	world.rain.intensity = 0.0
	world.rain.lightning_every = 0.0
	world.fog.density = 0.0
	ship().set_sea(0.0, 0.0)
	ship().set_heading(0.0, 0.0)
	creaking().volume_db = CREAK_DB_CALM
	liahona().modulate = Color.WHITE

# The ship's timbers groan louder or softer, over seconds.
func set_creaking(db: float, seconds := 3.0) -> void:
	var tween: Tween = world.create_tween()
	tween.tween_property(creaking(), "volume_db", db, seconds)
	await tween.finished

# The ship pitches harder (or eases back, at 1), over seconds: the whole sway
# scaled up on top of the storm (ShipSway.amount).
func heave(amount: float, seconds := 3.0) -> void:
	var tween: Tween = world.create_tween().set_trans(Tween.TRANS_SINE)
	tween.tween_property(ship(), "amount", amount, seconds)
	await tween.finished

# Below decks through the storm and just after it: Sariah and Lehi sick in
# their bunks, the rest sitting it out on their bunks or the floor, Nephi's
# wife and Sam's wife at the cribs with the babies. Chapters change a few.
const TENDING := {
	"ishmael_daughter_5": Vector2(462, 130),
	"ishmael_daughter_3": Vector2(500, 128),
}

func storm_hold() -> Dictionary:
	var plan := {
		"sariah": {"bed": "BunkNorth5", "berth": BunkBed.BOTTOM, "awake": true},
		"sister_2": {"bed": "BunkNorth5", "berth": BunkBed.TOP, "awake": true},
		"lehi": {"bed": "BunkNorth4", "berth": BunkBed.BOTTOM, "awake": true},
		"ishmael_wife": {"bunk_edge": "BunkNorth1"},
		"ishmael_daughter_1": {"bunk_edge": "BunkNorth2"},
		"joseph": {"bed": "BunkNorth2", "berth": BunkBed.TOP, "awake": true},
		"jacob": {"bed": "BunkNorth3", "berth": BunkBed.TOP, "awake": true},
		"sam": {"deck": LOWER, "at": Vector2(300, 150), "facing": "right", "sit": true},
		"zoram": {"deck": LOWER, "at": Vector2(336, 150), "facing": "left", "sit": true},
		"sister_1": {"deck": LOWER, "at": Vector2(318, 176), "facing": "up", "sit": true},
		"ishmael_son_2": {"deck": LOWER, "at": Vector2(380, 172), "facing": "left", "sit": true},
		"ishmael_daughter_2": {"bed": "BunkSouth1", "berth": BunkBed.TOP, "awake": true},
		"ishmael_daughter_4": {"bed": "BunkSouth5", "berth": BunkBed.TOP, "awake": true},
	}
	for tender in TENDING:
		plan[tender] = tending(tender)
	return plan

# A plan entry: at the cribs, bent over the babies.
func tending(cast_name: String) -> Dictionary:
	return {"deck": LOWER, "at": TENDING[cast_name], "facing": "up",
			"habit": Tend.new("up", Vector2i(2, 3), Vector2(1.0, 2.5))}

# Nephi bound to the mast, as ship_bound left him: on the upper deck at
# MAST_SPOT, facing down, the cords tight, unable to move.
func bind_nephi() -> void:
	disablePlayerControls()
	place_player(UPPER, MAST_SPOT, "down")
	getPlayer().play_idle()
	MastBonds.tied(getPlayer())

# --- Lamps ---

func set_lanterns_lit(lit: bool) -> void:
	for lantern_name in LANTERNS:
		var each := lantern(lantern_name)
		each.lit = lit
		each.lightable = false

# --- Music and the babies ---

# The drum and lyre, from the bow of the upper deck: loud there, fainter in
# the hold. The background music stops meanwhile.
func start_dance_music(spot: Vector2, fade_seconds := 1.0) -> void:
	world.music.stop()
	if not ResourceLoader.exists(DANCE_MUSIC_PATH):
		push_warning("No dance music yet: add %s" % DANCE_MUSIC_PATH)
		return
	if not is_instance_valid(_dance_music):
		_dance_music = AudioStreamPlayer2D.new()
		_dance_music.name = "DanceMusic"
		_dance_music.bus = GameSettings.MUSIC
		_dance_music.max_distance = 1400.0
		# A 32-bar cut of "The Dance at Dusk" whose end runs straight back
		# into its start, so it loops with no gap.
		var stream := load(DANCE_MUSIC_PATH) as AudioStream
		if stream is AudioStreamOggVorbis:
			stream.loop = true
		_dance_music.stream = stream
		upper().add_child(_dance_music)
	_dance_music.position = spot
	if not _dance_music.playing:
		_dance_music.volume_db = -40.0
		_dance_music.play()
	world.create_tween().tween_property(_dance_music, "volume_db", DANCE_MUSIC_DB, fade_seconds)
	_start_stomping(spot, fade_seconds)
	_start_laughing(spot)
	bassinets().fuss_every = BABY_FUSS_DANCING

func stop_dance_music(fade_seconds := 1.0) -> void:
	_stop_stomping(fade_seconds)
	_stop_laughing(fade_seconds)
	bassinets().fuss_every = BABY_FUSS_RARELY
	if not is_instance_valid(_dance_music) or not _dance_music.playing:
		return
	var tween: Tween = world.create_tween()
	tween.tween_property(_dance_music, "volume_db", -40.0, fade_seconds)
	tween.tween_callback(_dance_music.stop)
	await tween.finished

# The stomping starts with the music, beside it (DANCE_STOMP_PATHS).
func _start_stomping(spot: Vector2, fade_seconds: float) -> void:
	if not _stomps.is_empty() and not is_instance_valid(_stomps[0]):
		_stomps.clear()
	if _stomps.is_empty():
		for i in DANCE_STOMP_PATHS.size():
			var path := DANCE_STOMP_PATHS[i]
			if not ResourceLoader.exists(path):
				push_warning("No stomping yet: add %s" % path)
				continue
			var stomp := AudioStreamPlayer2D.new()
			stomp.name = "DanceStomp%d" % (i + 1)
			stomp.bus = GameSettings.SFX
			stomp.max_distance = 1400.0
			var stream := load(path) as AudioStream
			if stream is AudioStreamOggVorbis:
				stream.loop = true
			stomp.stream = stream
			upper().add_child(stomp)
			_stomps.append(stomp)
	for i in _stomps.size():
		var stomp := _stomps[i]
		stomp.position = spot + STOMP_SPREAD * (-1.0 if i % 2 == 0 else 1.0)
		if not stomp.playing:
			stomp.volume_db = -40.0
			# Each from its own point in its loop, so they never line up the same.
			stomp.play(randf() * stomp.stream.get_length())
		_swell(stomp, randf_range(STOMP_QUIET_DB, STOMP_LOUD_DB), fade_seconds)

# Toward to_db over seconds, then on to another level, and so on until stopped.
func _swell(stomp: AudioStreamPlayer2D, to_db: float, seconds: float) -> void:
	var old := (stomp.get_meta("swell") if stomp.has_meta("swell") else null) as Tween
	if old:
		old.kill()
	var tween := stomp.create_tween()
	stomp.set_meta("swell", tween)
	tween.tween_property(stomp, "volume_db", to_db, seconds).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(func() -> void:
		_swell(stomp, randf_range(STOMP_QUIET_DB, STOMP_LOUD_DB),
				randf_range(STOMP_SWELL_SECONDS.x, STOMP_SWELL_SECONDS.y)))

func _stop_stomping(fade_seconds: float) -> void:
	for stomp in _stomps:
		if not is_instance_valid(stomp) or not stomp.playing:
			continue
		var old := (stomp.get_meta("swell") if stomp.has_meta("swell") else null) as Tween
		if old:
			old.kill()
		var tween := stomp.create_tween()
		stomp.set_meta("swell", tween)
		tween.tween_property(stomp, "volume_db", -40.0, fade_seconds)
		tween.tween_callback(stomp.stop)

# Laughter among the dancers until _stop_laughing() (LAUGH_PATHS).
func _start_laughing(spot: Vector2) -> void:
	if _laughs.is_empty():
		for path in LAUGH_PATHS:
			if ResourceLoader.exists(path):
				_laughs.append(load(path) as AudioStream)
			else:
				push_warning("No laugh yet: add %s" % path)
	if _laughs.is_empty():
		return
	_laugh_run += 1
	_laugh_now_and_then(_laugh_run, spot)

func _stop_laughing(fade_seconds: float) -> void:
	_laugh_run += 1
	for player in _laughing:
		if is_instance_valid(player):
			player.create_tween().tween_property(player, "volume_db", -40.0, minf(fade_seconds, 0.5))
	_laughing.clear()

func _laugh_now_and_then(run: int, spot: Vector2) -> void:
	while true:
		await delay(randf_range(LAUGH_GAP_SECONDS.x, LAUGH_GAP_SECONDS.y))
		if run != _laugh_run:
			return
		_laugh(spot)
		if randf() < LAUGH_ALONG_CHANCE:
			await delay(randf_range(LAUGH_ALONG_SECONDS.x, LAUGH_ALONG_SECONDS.y))
			if run != _laugh_run:
				return
			_laugh(spot)

# One laugh, not the last one heard, from somewhere among the dancers.
func _laugh(spot: Vector2) -> void:
	var which := randi() % _laughs.size()
	if which == _last_laugh and _laughs.size() > 1:
		which = (which + 1 + randi() % (_laughs.size() - 1)) % _laughs.size()
	_last_laugh = which
	var player := AudioStreamPlayer2D.new()
	player.name = "DanceLaugh"
	player.bus = GameSettings.SFX
	player.max_distance = 1400.0
	player.stream = _laughs[which]
	player.volume_db = randf_range(LAUGH_DB.x, LAUGH_DB.y)
	player.pitch_scale = randf_range(LAUGH_PITCH.x, LAUGH_PITCH.y)
	player.position = spot + Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * LAUGH_SPREAD
	player.finished.connect(func() -> void:
		_laughing.erase(player)
		player.queue_free())
	upper().add_child(player)
	_laughing.append(player)
	player.play()

# The babies cry with the cry files that exist.
func give_babies_their_cry() -> void:
	var cries: Array[AudioStream] = []
	for path in BABY_CRY_PATHS:
		if ResourceLoader.exists(path):
			cries.append(load(path) as AudioStream)
		else:
			push_warning("No baby cry yet: add %s" % path)
	bassinets().cries = cries

# A baby in the hold wakes and cries, heard wherever Nephi is.
func baby_cries(seconds := 4.0) -> void:
	var cribs := bassinets()
	cribs.fuss(Bassinets.LEFT, seconds)
	var stream := cribs.current_cry()
	if stream == null:
		return
	# The cribs' own cry is placed at the crib; the same cry is heard upstairs too.
	var cry := AudioStreamPlayer.new()
	cry.bus = GameSettings.SFX
	cry.volume_db = -8.0
	cry.stream = stream
	world.add_child(cry)
	cry.finished.connect(cry.queue_free)
	cry.play()
