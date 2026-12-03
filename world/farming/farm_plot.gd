@tool
extends Node2D

class_name FarmPlot

# A field Nephi tills with the hoe and sows: size squares of 32 px, with this
# node at the top left corner of the first. It makes one FarmTile per square
# when the game runs. In the editor it only draws its outline.
#
# Use while standing on a square of it (ToolUse) works that square: holding
# the hoe (Player.hold_tool()), an untilled square is tilled; with seeds in
# his pack (InventoryItem.crop_id), a tilled, empty square is sown; holding
# the watering can with water in it (filled at a WaterSource), a sown square
# is watered in, and its seedling comes up. Until then it shows turned earth
# (FarmTile.CULTIVATED). A plot grows one crop, the first sown in it. A square on its own shows a small
# hole, and squares that make up a tilled 2x2 join into one field (FarmTile).
#
# Helpers work it too (characters/habits/field_work.gd): each claims a square
# that still needs the work (claim()), walks there and does it (work_by()).
# Who did each square is counted (worked_count()).
#
# Squares are counted in the plot, (0, 0) the top left. Nothing here is
# saved: a chapter sets the plot the way its checkpoint needs it, as in
#   var plot := getFarmPlot()
#   plot.till_all()
#   plot.plant_all("wheat", 2)     # grown that far, so already watered in
#   plot.plant_all("onion")        # sown, still to be watered
#   plot.water_all()               # and now come up
# and can wait for the work with await plot.fully_tilled.

# One more square tilled, sown or watered by Nephi (by is NEPHI) or a helper
# (their cast name). Not sent for till(), plant(), water() or the _all() calls.
signal tile_tilled(cell: Vector2i, by: String)
signal tile_planted(cell: Vector2i, by: String)
signal tile_watered(cell: Vector2i, by: String)
# Every square is tilled, sown or watered, the last one by Nephi or a helper.
signal fully_tilled
signal fully_planted
signal fully_watered

const TILE := 32
const HOE := &"hoe"
const WATERING_CAN := &"watering_can"
const NEPHI := "nephi"
# The kinds of work, for claim(), work_by() and worked_count().
const TILL := &"till"
const PLANT := &"plant"
const WATER := &"water"
const SEED_ICON := preload("res://world/farming/seed_icon.tres")
const OUTLINE_COLOR := Color(0.55, 0.35, 0.2, 0.9)

## Squares across and down.
@export var size := Vector2i(5, 5):
	set(value):
		size = value.max(Vector2i.ONE)
		queue_redraw()
## Off: the hoe does nothing here until a chapter turns it on.
@export var tillable := true
## Off: seeds cannot be sown here until a chapter turns it on.
@export var plantable := true

## What grows here: the first crop sown, or one a chapter sets. null until then.
var crop: Crop

## A soft pulsing light over the whole field (FieldGlow), to show Nephi
## where to work. Chapters turn it on and off.
var glowing := false:
	set(value):
		glowing = value
		if _glow:
			_glow.visible = value
			_glow.set_process(value)

var _tiles := {}
# Squares a helper is on the way to work: cell -> who claimed it.
var _claims := {}
# Squares worked by each, kind -> {who: count}.
var _worked := {TILL: {}, PLANT: {}, WATER: {}}
var _glow: FieldGlow

func _ready() -> void:
	if Engine.is_editor_hint():
		return
	add_to_group(ToolUse.GROUP)
	y_sort_enabled = true
	for y in size.y:
		for x in size.x:
			var tile := FarmTile.new()
			tile.cell = Vector2i(x, y)
			tile.name = "Tile_%d_%d" % [x, y]
			tile.position = Vector2(x * TILE + TILE / 2.0, y * TILE + TILE / 2.0)
			tile.soil_changed.connect(_refresh_soil)
			add_child(tile)
			_tiles[tile.cell] = tile
	_glow = FieldGlow.new()
	_glow.name = "Glow"
	_glow.size = Vector2(size * TILE)
	add_child(_glow)
	glowing = glowing
	_refresh_soil()

func _draw() -> void:
	if Engine.is_editor_hint():
		draw_rect(Rect2(Vector2.ZERO, Vector2(size * TILE)), OUTLINE_COLOR, false, 1.0)

# --- Squares ---

func has_cell(cell: Vector2i) -> bool:
	return _tiles.has(cell)

func tile(cell: Vector2i) -> FarmTile:
	return _tiles.get(cell)

func tiles() -> Array[FarmTile]:
	var found: Array[FarmTile] = []
	for cell in _tiles:
		found.append(_tiles[cell])
	return found

# The square under a point in the world, or (-1, -1) off the plot.
func cell_at(global_point: Vector2) -> Vector2i:
	var cell := Vector2i((to_local(global_point) / TILE).floor())
	return cell if has_cell(cell) else Vector2i(-1, -1)

# The middle of a square, in the world: for walkPlayerTo or guidance.
func cell_center(cell: Vector2i) -> Vector2:
	return to_global(Vector2(cell * TILE) + Vector2.ONE * TILE / 2.0)

func is_tilled(cell: Vector2i) -> bool:
	return has_cell(cell) and _tiles[cell].tilled

func tilled_count() -> int:
	var count := 0
	for cell in _tiles:
		if _tiles[cell].tilled:
			count += 1
	return count

func is_fully_tilled() -> bool:
	return not _tiles.is_empty() and tilled_count() == _tiles.size()

func is_planted(cell: Vector2i) -> bool:
	return has_cell(cell) and _tiles[cell].crop != null

func planted_count() -> int:
	var count := 0
	for cell in _tiles:
		if _tiles[cell].crop != null:
			count += 1
	return count

func is_fully_planted() -> bool:
	return not _tiles.is_empty() and planted_count() == _tiles.size()

# Sown and watered in: the seedling is up.
func is_watered(cell: Vector2i) -> bool:
	return is_planted(cell) and _tiles[cell].sprouted

func watered_count() -> int:
	var count := 0
	for cell in _tiles:
		if is_watered(cell):
			count += 1
	return count

func is_fully_watered() -> bool:
	return not _tiles.is_empty() and watered_count() == _tiles.size()

# How many squares who (NEPHI, or a helper's cast name) has done of kind
# (TILL, PLANT or WATER). With no who, everyone's.
func worked_count(kind: StringName, who: String = "") -> int:
	var counts: Dictionary = _worked[kind]
	if who != "":
		return counts.get(who, 0)
	var total := 0
	for name in counts:
		total += counts[name]
	return total

# --- Setting it up (chapters) ---

func till(cell: Vector2i) -> void:
	if has_cell(cell):
		_tiles[cell].tilled = true

func till_all() -> void:
	for cell in _tiles:
		_tiles[cell].tilled = true

# Back to grass: nothing tilled, planted or watered.
func clear() -> void:
	for cell in _tiles:
		var square: FarmTile = _tiles[cell]
		square.crop = null
		square.stage = 0
		square.harvested = false
		square.produce_waiting = false
		square.watered = false
		square.sprouted = false
		square.tilled = false
	crop = null
	glowing = false
	_claims.clear()
	_worked = {TILL: {}, PLANT: {}, WATER: {}}

# what is a Crop or its id ("onion"). Planting tills the square too, and
# the first crop planted becomes the plot's crop. At stage 0 the seed still
# wants watering in (water()); a later stage has come up already.
func plant(cell: Vector2i, what: Variant, stage: int = 0) -> void:
	if not has_cell(cell):
		return
	var square: FarmTile = _tiles[cell]
	square.tilled = true
	square.crop = what if what is Crop or what == null else Crop.find(StringName(what))
	if crop == null:
		crop = square.crop
	square.stage = stage
	square.sprouted = stage > 0
	square.harvested = false
	square.produce_waiting = false

func plant_all(what: Variant, stage: int = 0) -> void:
	var found: Crop = what if what is Crop else Crop.find(StringName(what))
	for cell in _tiles:
		plant(cell, found, stage)

func set_stage(cell: Vector2i, stage: int) -> void:
	if has_cell(cell):
		_tiles[cell].stage = stage
		if stage > 0:
			_tiles[cell].sprouted = true

# Waters a sown square in: the earth darkens and its seedling comes up.
func water(cell: Vector2i) -> void:
	if is_planted(cell):
		_tiles[cell].watered = true
		_tiles[cell].sprouted = true

func water_all() -> void:
	for cell in _tiles:
		water(cell)

func set_watered(cell: Vector2i, watered: bool) -> void:
	if has_cell(cell):
		_tiles[cell].watered = watered

# Picks what grows there: the plant shows its harvested picture and the food
# lies on the square (crop.produce) until take_produce(). Nothing planted,
# nothing happens.
func harvest(cell: Vector2i) -> void:
	if not has_cell(cell) or _tiles[cell].crop == null:
		return
	_tiles[cell].harvested = true
	_tiles[cell].produce_waiting = true

func harvest_all() -> void:
	for cell in _tiles:
		harvest(cell)

func has_produce(cell: Vector2i) -> bool:
	return has_cell(cell) and _tiles[cell].harvested and _tiles[cell].produce_waiting

# The food on a harvested square taken away. Returns its crop, or null if
# there was none.
func take_produce(cell: Vector2i) -> Crop:
	if not has_produce(cell):
		return null
	_tiles[cell].produce_waiting = false
	return _tiles[cell].crop

# --- Nephi's Use (ToolUse) ---

# What Use would do on the square at at: TILL, PLANT, WATER, or &"" for
# nothing.
func _work_for(worker: Node, at: Vector2) -> StringName:
	if not is_visible_in_tree():
		return &""
	var cell := cell_at(at)
	if not has_cell(cell):
		return &""
	if not is_tilled(cell):
		return TILL if tillable and _holds(worker, HOE) else &""
	if is_planted(cell):
		var water_left: int = worker.get("water_left") if worker.get("water_left") != null else 0
		return WATER if not is_watered(cell) and _holds(worker, WATERING_CAN) and water_left > 0 else &""
	if not plantable or not worker.has_method("seed_crop"):
		return &""
	var seeds: Crop = worker.seed_crop()
	if seeds == null or (crop != null and crop.id != seeds.id):
		return &""
	return PLANT

func _holds(worker: Node, tool_id: StringName) -> bool:
	return worker.has_method("is_holding") and worker.is_holding(tool_id)

func can_work(worker: Node, at: Vector2) -> bool:
	return _work_for(worker, at) != &""

func work(worker: Node, at: Vector2) -> void:
	var kind := _work_for(worker, at)
	var cell := cell_at(at)
	if kind == TILL:
		work_by(TILL, cell, NEPHI)
	elif kind == PLANT:
		var seeds: Crop = worker.seed_crop()
		if worker.use_seed():
			if crop == null:
				crop = seeds
			work_by(PLANT, cell, NEPHI)
	elif kind == WATER:
		if worker.use_water():
			work_by(WATER, cell, NEPHI)

func work_icon(worker: Node, at: Vector2) -> Texture2D:
	match _work_for(worker, at):
		TILL, WATER:
			return worker.held_tool.icon
		PLANT:
			return SEED_ICON
	return null

# --- Helpers ---

# True while the square still wants that work: tilling on grass, sowing on
# tilled earth with nothing in it (once the plot has its crop), watering on a
# sown square not yet watered in.
func needs(kind: StringName, cell: Vector2i) -> bool:
	if not has_cell(cell):
		return false
	if kind == TILL:
		return not is_tilled(cell)
	if kind == WATER:
		return is_planted(cell) and not is_watered(cell)
	return crop != null and is_tilled(cell) and not is_planted(cell)

# Squares that still want kind of work.
func remaining(kind: StringName) -> int:
	var count := 0
	for cell in _tiles:
		if needs(kind, cell):
			count += 1
	return count

# The square a helper should do next: the one nearest near (world pixels)
# that wants kind of work, no one else has claimed, and Nephi is not standing
# on (unless even_under_nephi, for the last one when he stays put on it). It
# is theirs until they work it or release_claim(). (-1, -1) for none.
func claim(kind: StringName, who: Node, near: Vector2, even_under_nephi := false) -> Vector2i:
	release_claim(who)
	var player := get_tree().get_first_node_in_group("player") as Node2D
	var under_player := cell_at(player.global_position) if player and not even_under_nephi else Vector2i(-1, -1)
	var best := Vector2i(-1, -1)
	var best_distance := INF
	for cell: Vector2i in _tiles:
		if not needs(kind, cell) or _claims.has(cell) or cell == under_player:
			continue
		var distance := cell_center(cell).distance_squared_to(near)
		if distance < best_distance:
			best_distance = distance
			best = cell
	if best != Vector2i(-1, -1):
		_claims[best] = who
	return best

func release_claim(who: Node) -> void:
	for cell in _claims.keys():
		if _claims[cell] == who:
			_claims.erase(cell)

# Does kind of work on a square for who (NEPHI or a cast name), if it still
# wants it, and tells: tile_tilled, tile_planted or tile_watered, then
# fully_tilled, fully_planted or fully_watered with the last. Sowing sows the
# plot's crop. False if the square did not want it.
func work_by(kind: StringName, cell: Vector2i, who: String) -> bool:
	if not needs(kind, cell):
		return false
	_claims.erase(cell)
	var counts: Dictionary = _worked[kind]
	counts[who] = counts.get(who, 0) + 1
	if kind == TILL:
		till(cell)
		tile_tilled.emit(cell, who)
		if is_fully_tilled():
			fully_tilled.emit()
	elif kind == WATER:
		water(cell)
		_tiles[cell].splash()
		tile_watered.emit(cell, who)
		if is_fully_watered():
			fully_watered.emit()
	else:
		plant(cell, crop)
		tile_planted.emit(cell, who)
		if is_fully_planted():
			fully_planted.emit()
	return true

# --- How the earth joins ---

# A tilled square joins the field once it is in a fully tilled 2x2.
func _is_joined(cell: Vector2i) -> bool:
	if not is_tilled(cell):
		return false
	for corner in [Vector2i(-1, -1), Vector2i(0, -1), Vector2i(-1, 0), Vector2i(0, 0)]:
		var top_left: Vector2i = cell + corner
		if is_tilled(top_left) and is_tilled(top_left + Vector2i(1, 0)) \
				and is_tilled(top_left + Vector2i(0, 1)) and is_tilled(top_left + Vector2i(1, 1)):
			return true
	return false

func _refresh_soil() -> void:
	var joined := {}
	for cell in _tiles:
		joined[cell] = _is_joined(cell)
	for cell in _tiles:
		var mask := 0
		for bit in FarmTile.NEIGHBOURS:
			if joined.get(cell + FarmTile.NEIGHBOURS[bit], false):
				mask |= bit
		_tiles[cell].show_soil(joined[cell], mask)
