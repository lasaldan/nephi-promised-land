extends ShipChapter

# The first planting in the promised land (1 Nephi 18:24): "we did begin to
# till the earth, and we began to plant seeds; yea, we did put all our seeds
# into the earth, which we had brought from the land of Jerusalem."
#
# Six fields of 5x5 squares (FarmPlot, FarmPlot2 .. FarmPlot6 in the
# PromisedLand's Set), the hoe lying beside the first. Nephi picks a field
# and starts tilling it. Once HELP_AFTER squares of it are tilled, two of the
# men (MEN) come and till the rest square by square (FieldWork), then stand
# aside. Then Nephi gets seeds from Sariah, who sits under the palm by the
# bridge with the seed sack, handing out one crop at a time (CROPS), and
# sows the first squares of a tilled field; two men come and sow the rest.
# Then he swaps the hoe for the watering can lying beside it, fills it at
# the stream (the Set's Stream, a WaterSource) and waters the first seeds in,
# and two of the wives (WIVES) come and water the rest, back and forth to
# the stream. Nephi can work alongside them, or go on to the next field while
# they finish. Whoever has no field to help on tends the watered fields. All
# six watered, Lehi speaks, and the verse.
#
# Nephi doing more squares of a field than his helpers earns ACHIEVEMENT.
#
# The fields to work glow (FarmPlot.glowing): every untouched field until
# Nephi digs into one, then only his until he has watered his squares of it
# and the helpers are watering the rest; then the untouched ones again.
#
# It plays on the ShipAtSea Set beside the PromisedLand, like land_arrival,
# so the ship stays moored off the beach and the family are the ship's
# people (ShipChapter.person()), now ashore. Nothing about the fields is
# saved; the chapter starts them as grass.

const Arrival := preload("res://story/chapters/land_arrival.gd")

const MORNING := 8.5
# Seconds the closing verse stays up after it has been read, before it rolls
# away and Nephi is free.
const VERSE_SECONDS := 6.0

# The Settlement stage (world/promised_land/settlement.gd) this chapter shows:
# the Fields stage, with the fields, tools and seed sack.
const SETTLEMENT_STAGE := 2
const PLOTS: Array[String] = ["FarmPlot", "FarmPlot2", "FarmPlot3", "FarmPlot4", "FarmPlot5", "FarmPlot6"]
# Sariah hands them out in this order, SEEDS_EACH at a time.
const CROPS: Array[String] = ["wheat", "peas", "onion", "lettuce", "cucumber", "watermelon"]
const SEEDS_EACH := 25
# Squares Nephi tills, sows or waters of a field before helpers come for the
# rest.
const HELP_AFTER := 5
# The helpers, two to a field: the men till and sow, the wives water (so
# the watering keeps up with the men), and anyone free takes whatever is
# waiting. Free, they tend the watered fields.
const MEN: Array[String] = ["sam", "zoram", "ishmael_son_1", "ishmael_son_2"]
const WIVES: Array[String] = ["ishmael_daughter_5", "ishmael_daughter_3", "ishmael_daughter_1"]
const ACHIEVEMENT := "outworked_helpers"
# How near Sariah (tiles) Nephi comes for her to hand him seeds.
const SEED_REACH := 1.6

# In the PromisedLand's tiles. Sariah sits in the palm's shade by the bridge,
# the seed sack (SeedSack, in the Set's Fields stage) beside her.
const NEPHI_START := Vector2(13.5, -29.6)
const SARIAH_AT := Vector2(15.0, -27.4)
# Where each stands at the start, and which way: [tile, facing, what], what
# being a Station action or "meander" (wandering about there).
const PLACES := {
	"sariah": [SARIAH_AT, "left", "sit_lean"],
	"lehi": [Vector2(14.3, -28.2), "right", "stand"],
	"sam": [Vector2(13.5, -32.6), "left", "stand"],
	"zoram": [Vector2(13.5, -31.6), "left", "stand"],
	"ishmael_son_1": [Vector2(13.5, -27.0), "left", "stand"],
	"ishmael_son_2": [Vector2(13.5, -26.0), "left", "stand"],
	"ishmael_daughter_5": [Vector2(14.4, -26.3), "right", "stand"],
	"ishmael_daughter_3": [Vector2(15.3, -25.9), "up", "stand"],
	"ishmael_daughter_1": [Vector2(16.0, -26.6), "left", "stand"],
	"laman": [Vector2(-7.0, -33.0), "right", "sit_ground"],
	"lemuel": [Vector2(-7.0, -31.8), "right", "sit_ground"],
	"jacob": [Vector2(20.0, -30.5), "down", "meander"],
	"joseph": [Vector2(20.8, -29.6), "down", "meander"],
	"sister_1": [Vector2(21.0, -29.0), "down", "meander"],
	"sister_2": [Vector2(21.5, -31.0), "down", "meander"],
	"ishmael_wife": [Vector2(20.5, -32.2), "down", "sit_lean"],
	"ishmael_daughter_2": [Vector2(19.6, -28.6), "down", "meander"],
	"ishmael_daughter_4": [Vector2(22.0, -30.0), "down", "meander"],
}
const MEANDER_TILES := 1.5

var _plots: Array[FarmPlot] = []
# Fields whose tilling, or sowing, the helpers have been asked to finish.
var _till_called := {}
var _plant_called := {}
var _water_called := {}
# Helping asked for, not yet started: [plot, kind], waiting on two free men.
var _wanted: Array = []
# Each man's job (FieldWork), and the field he last helped on.
var _jobs := {}
var _last_field := {}
# Crops Sariah has handed out so far.
var _crops_given := 0
var _said := {}
var _tending_started := false

func _init() -> void:
	id = "land_planting"
	title = "Till the Earth"
	starts_after = "land_camp"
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

	# The land, and the ship moored off its beach as land_arrival left it.
	land().activate()
	Settlement.of(land()).show_stage(SETTLEMENT_STAGE)
	# The camp's fire, out since the night (land_camp).
	(land().get_prop("Firepit") as Firepit).lit = false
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

	_plots.clear()
	for plot_name in PLOTS:
		var plot := land().get_prop(plot_name) as FarmPlot
		plot.clear()
		plot.tillable = true
		plot.plantable = true
		_plots.append(plot)
	takeTool()
	for pickup in ["HoePickup", "WateringCanPickup"]:
		(land().get_prop(pickup) as ToolPickup).set_taken(false)
	world.player.water_left = 0
	world.player.empty_inventory(false)
	setPickupList()

	_light_fields()
	for cast_name in PLACES:
		_place(cast_name)
	var player := getPlayer()
	player.global_position = land().to_global(NEPHI_START * 32)
	player.facing = "left"
	player.visible = true
	(world.player.get_node("Camera") as Camera2D).reset_smoothing()

func play():
	screenFade().fade_in()
	await delay(1.0)
	await show_dialogue("planting_opening")
	showHud()
	enablePlayerControls()

	for plot in _plots:
		plot.fully_tilled.connect(_on_done.bind(plot, FarmPlot.TILL))
		plot.fully_planted.connect(_on_done.bind(plot, FarmPlot.PLANT))
		plot.fully_watered.connect(_on_done.bind(plot, FarmPlot.WATER))
		plot.tile_planted.connect(_on_planted.bind(plot))

	var guidance := setGuidance(_goal)
	while not _all_watered():
		await _call_helpers()
		_show_quest()
		_light_fields()
		if _seeds_wanted() and _near_sariah() and SmallTalk.free_to_talk(world.get_tree()):
			await _hand_out_seeds()
		await nextFrame()
	clearGuidance(guidance)
	world.setQuest("")
	for plot in _plots:
		plot.glowing = false

	# Everyone in, and the verse.
	disablePlayerControls()
	await delay(1.5)
	await show_dialogue("planting_done")
	await showScroll("1_nephi_18_24")
	await waitForScrollVoice()
	await delay(VERSE_SECONDS)
	await hideScroll()
	enablePlayerControls()

# --- The family ---

func land() -> ChapterContent:
	return world.get_node("Chapters/PromisedLand") as ChapterContent

# A spot in the PromisedLand's tiles as tiles in the world, where everyone
# ashore stands (for habits and go_to()).
func land_tile(tile: Vector2) -> Vector2:
	return world.to_local(land().to_global(tile * 32)) / 32.0

func _place(cast_name: String) -> void:
	var npc := person(cast_name)
	if npc == null:
		return
	out_of_bed(npc)
	to_world(npc)
	npc.reappear()
	var place: Array = PLACES[cast_name]
	var tile := land_tile(place[0])
	npc.release()
	npc.set_habit(null)
	npc.position = tile * 32
	npc.facing = place[1]
	npc.order_walks_navigate = true
	if place[2] == "meander":
		npc.set_habit(Meander.new(MEANDER_TILES, tile))
	else:
		npc.set_habit(Station.new(tile, place[1], place[2]))

# --- Helpers ---

# Two men for any field that wants them: tilling once HELP_AFTER squares of
# it are tilled, sowing once HELP_AFTER are sown and it is all tilled,
# watering once HELP_AFTER are watered and it is all sown.
func _call_helpers() -> void:
	for plot in _plots:
		if not _till_called.has(plot) and plot.tilled_count() >= HELP_AFTER:
			_till_called[plot] = true
			if not plot.is_fully_tilled():
				_wanted.append([plot, FarmPlot.TILL])
		if not _plant_called.has(plot) and plot.planted_count() >= HELP_AFTER:
			_plant_called[plot] = true
			if not plot.is_fully_planted():
				_wanted.append([plot, FarmPlot.PLANT])
		if not _water_called.has(plot) and plot.watered_count() >= HELP_AFTER:
			_water_called[plot] = true
			if not plot.is_fully_watered():
				_wanted.append([plot, FarmPlot.WATER])
	for want in _wanted.duplicate():
		var plot: FarmPlot = want[0]
		var kind: StringName = want[1]
		# Sowing waits for the tilling to be done, so a square is not sown
		# under a hoe.
		if kind == FarmPlot.PLANT and not plot.is_fully_tilled() \
				or kind == FarmPlot.WATER and not plot.is_fully_planted():
			continue
		if plot.remaining(kind) == 0:
			_wanted.erase(want)
			continue
		var pair := _free_helpers(plot, kind)
		if pair.size() < 2:
			continue
		_wanted.erase(want)
		for i in pair.size():
			var npc: Npc = pair[i]
			var aside := land_tile(_corner(plot) + Vector2(1.5 + 2 * i, 5.5))
			var job := FieldWork.new(plot, kind, aside, "up")
			_jobs[npc] = job
			_last_field[npc] = plot
			npc.set_habit(job)
		var line := "planting_helpers_" + String(kind)
		if not _said.has(line):
			_said[line] = true
			await show_dialogue(line)

# Two helpers not working a field: for watering the wives first, for the
# rest the men first, then anyone free, so no field waits while someone
# stands idle. Among each, those who last helped on this field first.
func _free_helpers(plot: FarmPlot, kind: StringName) -> Array[Npc]:
	var first: Array = WIVES if kind == FarmPlot.WATER else MEN
	var then: Array = MEN if kind == FarmPlot.WATER else WIVES
	var free: Array[Npc] = []
	for group in [first, then]:
		var found: Array[Npc] = []
		for cast_name in group:
			var npc := person(cast_name)
			var job: FieldWork = _jobs.get(npc)
			if job == null or job.is_done():
				found.append(npc)
		found.sort_custom(func(a: Npc, b: Npc) -> bool:
			return _last_field.get(a) == plot and _last_field.get(b) != plot)
		free.append_array(found)
	return free.slice(0, 2)

# The field's top left, in the PromisedLand's tiles.
func _corner(plot: FarmPlot) -> Vector2:
	return land().to_local(plot.global_position) / 32.0

# A field all tilled, sown or watered. More done by Nephi than by his
# helpers earns the achievement. Once sown, any seeds he has left of it are
# used up. Once watered, the fields that are done get tended.
func _on_done(plot: FarmPlot, kind: StringName) -> void:
	var by_nephi := plot.worked_count(kind, FarmPlot.NEPHI)
	if by_nephi > plot.worked_count(kind) - by_nephi:
		StoryState.unlock_achievement(ACHIEVEMENT)
	if kind == FarmPlot.WATER:
		_tend()
	if kind != FarmPlot.PLANT:
		return
	var player = world.player
	var seeds: Crop = player.seed_crop()
	if seeds and plot.crop and seeds.id == plot.crop.id:
		player.empty_inventory()
	_open_fields()

# His seeds go in the first field he sows them in: the other empty fields
# wait until he has none left.
func _on_planted(_cell: Vector2i, by: String, plot: FarmPlot) -> void:
	if by != FarmPlot.NEPHI:
		return
	for other in _plots:
		if other != plot and other.crop == null:
			other.plantable = false

func _open_fields() -> void:
	for plot in _plots:
		plot.plantable = true

# The men and wives with no field to help on walk among the watered fields
# tending them.
func _tend() -> void:
	var sown: Array[FarmPlot] = []
	for plot in _plots:
		if plot.is_fully_watered():
			sown.append(plot)
	if sown.is_empty():
		return
	var tenders: Array[Npc] = []
	for cast_name in MEN + WIVES:
		var npc := person(cast_name)
		var job: FieldWork = _jobs.get(npc)
		if job == null or job.is_done():
			tenders.append(npc)
			_jobs.erase(npc)
	for npc in tenders:
		var spots: Array = []
		for i in 4:
			var plot: FarmPlot = sown.pick_random()
			var cell := Vector2i(randi_range(0, plot.size.x - 1), randi_range(0, plot.size.y - 1))
			spots.append({"tile": world.to_local(plot.cell_center(cell)) / 32.0,
					"facing": ["down", "left", "right"], "works": Vector2i(2, 4)})
		npc.set_habit(Patrol.new(spots))

# --- Seeds ---

# Sariah has seeds to give, Nephi has none to sow (none left, or the
# helpers are sowing the rest of his field), and a field is tilled far
# enough for helpers and still has nothing sown in it.
func _seeds_wanted() -> bool:
	if _crops_given >= CROPS.size():
		return false
	if world.player.seed_count() > 0:
		var sowing := _sowing()
		if sowing == null or not _plant_called.has(sowing):
			return false
	for plot in _plots:
		if _till_called.has(plot) and plot.crop == null:
			return true
	return false

func _near_sariah() -> bool:
	var sariah := person("sariah")
	return world.player.global_position.distance_to(sariah.global_position) <= SEED_REACH * 32.0

func _hand_out_seeds() -> void:
	var crop := Crop.find(StringName(CROPS[_crops_given]))
	_crops_given += 1
	faceToward(world.player, person("sariah"))
	await show_dialogue("planting_seeds_" + CROPS[_crops_given - 1])
	# Any of the last seeds he still has go back in the sack.
	world.player.empty_inventory()
	_open_fields()
	setPickupList(crop.seed_name())
	var item := crop.seeds()
	for i in SEEDS_EACH:
		world.player.add_to_inventory(item)
	setPickupList()

# --- What to do next ---

# The field he is sowing: the one with his seeds' crop, still to be sown.
func _sowing() -> FarmPlot:
	var seeds: Crop = world.player.seed_crop()
	if seeds == null:
		return null
	for plot in _plots:
		if plot.crop and plot.crop.id == seeds.id and not plot.is_fully_planted():
			return plot
	return null

# A field he has started tilling that the helpers have not come to.
func _tilling() -> FarmPlot:
	for plot in _plots:
		if plot.tilled_count() > 0 and not _till_called.has(plot):
			return plot
	return null

func _untouched() -> Array[FarmPlot]:
	var found: Array[FarmPlot] = []
	for plot in _plots:
		if plot.tilled_count() == 0:
			found.append(plot)
	return found

# Fields Nephi has dug into and not yet handed to the waterers.
func _his_fields() -> Array[FarmPlot]:
	var found: Array[FarmPlot] = []
	for plot in _plots:
		if plot.tilled_count() > 0 and not _water_called.has(plot):
			found.append(plot)
	return found

# His fields glow while he has one; otherwise the untouched ones, to start.
func _light_fields() -> void:
	var lit := _his_fields()
	if lit.is_empty():
		lit = _untouched()
	for plot in _plots:
		plot.glowing = plot in lit

# A field he has sown his squares of and still has his squares to water.
func _watering() -> FarmPlot:
	for plot in _plots:
		if _plant_called.has(plot) and not _water_called.has(plot):
			return plot
	return null

func _can_pickup() -> Node2D:
	return land().get_prop("WateringCanPickup") as Node2D

func _stream() -> WaterSource:
	return land().get_prop("Stream") as WaterSource

func _all_watered() -> bool:
	for plot in _plots:
		if not plot.is_fully_watered():
			return false
	return true

func _show_quest() -> void:
	var player = world.player
	var sowing := _sowing()
	if player.seed_count() > 0 and (sowing == null or not _plant_called.has(sowing)):
		if sowing:
			world.setQuest("quest_sow_left", "", HELP_AFTER - sowing.planted_count())
		else:
			world.setQuest("quest_sow_seeds")
	elif _watering():
		if not player.is_holding(FarmPlot.WATERING_CAN):
			world.setQuest("quest_take_can")
		elif player.water_left <= 0:
			world.setQuest("quest_fill_can")
		else:
			world.setQuest("quest_water_left", "", maxi(1, HELP_AFTER - _watering().watered_count()))
	elif _seeds_wanted():
		world.setQuest("quest_seeds_from_mother")
	elif not player.is_holding(FarmPlot.HOE) and (_tilling() or not _untouched().is_empty()):
		world.setQuest("quest_take_hoe")
	elif _tilling():
		world.setQuest("quest_till_left", "", HELP_AFTER - _tilling().tilled_count())
	elif _untouched().size() == PLOTS.size():
		world.setQuest("quest_till_a_field")
	elif not _untouched().is_empty():
		world.setQuest("quest_till_next_field")
	else:
		world.setQuest("quest_finish_fields")

# Where a prayer for guidance points, following _show_quest().
func _goal() -> Variant:
	var player = world.player
	var feet: Vector2 = player.global_position
	var sowing := _sowing()
	if player.seed_count() > 0 and (sowing == null or not _plant_called.has(sowing)):
		for plot in ([sowing] if sowing else _plots):
			if plot.plantable:
				var cell := _nearest(plot, feet, func(c: Vector2i) -> bool: return plot.is_tilled(c) and not plot.is_planted(c))
				if cell != Vector2i(-1, -1):
					return plot.cell_center(cell)
		return null
	if _watering():
		if not player.is_holding(FarmPlot.WATERING_CAN):
			return _can_pickup().global_position
		if player.water_left <= 0:
			return _stream().bank_near(feet)
		var watering := _watering()
		var spot := _nearest(watering, feet, func(c: Vector2i) -> bool: return watering.needs(FarmPlot.WATER, c))
		return watering.cell_center(spot) if spot != Vector2i(-1, -1) else null
	if _seeds_wanted():
		return person("sariah").global_position
	if not player.is_holding(FarmPlot.HOE) and (_tilling() or not _untouched().is_empty()):
		return (land().get_prop("HoePickup") as Node2D).global_position
	var field := _tilling()
	if field == null and not _untouched().is_empty():
		field = _untouched()[0]
		for plot in _untouched():
			if plot.cell_center(Vector2i(2, 2)).distance_to(feet) < field.cell_center(Vector2i(2, 2)).distance_to(feet):
				field = plot
	if field:
		var cell := _nearest(field, feet, func(c: Vector2i) -> bool: return not field.is_tilled(c))
		return field.cell_center(cell) if cell != Vector2i(-1, -1) else null
	return null

func _nearest(plot: FarmPlot, from: Vector2, wanted: Callable) -> Vector2i:
	var best := Vector2i(-1, -1)
	for tile in plot.tiles():
		if wanted.call(tile.cell) and (best == Vector2i(-1, -1) \
				or plot.cell_center(tile.cell).distance_to(from) < plot.cell_center(best).distance_to(from)):
			best = tile.cell
	return best
