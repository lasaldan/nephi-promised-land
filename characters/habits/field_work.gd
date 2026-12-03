extends Habit

class_name FieldWork

# Helping on a FarmPlot (world/farming/farm_plot.gd), square by square: claim
# the nearest square that still wants the work (FarmPlot.claim()), walk onto
# it, work it a couple of cycles, and do it (FarmPlot.work_by(), counted as
# theirs). Tilling, they carry the hoe (ToolLayers); watering, the watering
# can, which starts empty: they walk to the nearest bank of a WaterSource to
# fill it, and back again whenever it runs dry. Once nothing is left to
# claim, they walk to aside (a tile) and stand there facing aside_facing,
# and finished is sent. A square Nephi or the other helper gets to first is
# just left for the next.
#   sam.set_habit(FieldWork.new(plot, FarmPlot.TILL, Vector2(14, -30), "left"))

signal finished

const WORK_CYCLE := 0.8
# Work cycles on each square, and the breath between squares.
const CYCLES := Vector2i(1, 2)
# Their pace between squares (Npc.walk_speed units), brisker than an amble.
const WALK_SPEED := 4.0
# Work cycles dipping the can in the stream to fill it.
const FILL_CYCLES := 2
const BETWEEN_SQUARES := Vector2(0.2, 0.6)
# Seconds before looking again when every square left is claimed or under
# Nephi.
const LOOK_AGAIN := 0.6
# Looks before they work the square Nephi stands on anyway, when it is the
# only one left.
const LOOKS_BEFORE_NEPHIS := 5
const HOE := &"hoe"
const CAN := &"watering_can"

enum { CHOOSING, WALKING, WORKING, PAUSING, GOING_ASIDE, DONE, TO_WATER }

var plot: FarmPlot
var kind: StringName
var aside: Vector2
var aside_facing: String

var _state := CHOOSING
var _cell := Vector2i(-1, -1)
var _cycles_left := 0
var _work_left := 0.0
var _looks := 0
# Squares the can will still water.
var _water_left := 0
# The work cycle under way is filling the can, not working a square.
var _state_filling := false


func _init(field: FarmPlot, work_kind: StringName, aside_tile: Vector2, facing_aside := "down") -> void:
	plot = field
	kind = work_kind
	aside = aside_tile
	aside_facing = facing_aside
	fidgets = false

func start() -> void:
	match kind:
		FarmPlot.TILL:
			_carry(HeldTool.find(HOE))
		FarmPlot.WATER:
			_carry(HeldTool.find(CAN))
		_:
			_carry(null)
	_choose()

func resume() -> void:
	if _state == DONE:
		npc.facing = aside_facing
	elif _state == GOING_ASIDE:
		_go_aside()
	elif _state == TO_WATER or _state_filling:
		_go_fill()
	else:
		_choose()

func stop() -> void:
	npc.working = false
	if is_instance_valid(plot):
		plot.release_claim(npc)
	_carry(null)

func is_done() -> bool:
	return _state == DONE

func tick(delta: float) -> void:
	match _state:
		CHOOSING:
			if resting(delta):
				return
			_choose()
		WALKING:
			if npc.is_walking():
				return
			if not plot.needs(kind, _cell):
				_choose()
				return
			# Square on the square, whatever the walk left over.
			npc.position = _tile_of(_cell) * Npc.TILE
			npc.facing = ["down", "left", "right"].pick_random()
			_cycles_left = randi_range(CYCLES.x, CYCLES.y)
			_swing()
		WORKING:
			_work_left -= delta
			if _work_left > 0.0:
				return
			_cycles_left -= 1
			if _cycles_left > 0:
				_swing()
				return
			npc.working = false
			if _state_filling:
				_state_filling = false
				_water_left = _can().capacity
				_choose()
				return
			if plot.work_by(kind, _cell, Cast.name_of(npc)) and kind == FarmPlot.WATER:
				_water_left -= 1
			_cell = Vector2i(-1, -1)
			rest(randf_range(BETWEEN_SQUARES.x, BETWEEN_SQUARES.y))
			_state = PAUSING
		PAUSING:
			if resting(delta):
				return
			_choose()
		TO_WATER:
			if npc.is_walking():
				return
			var source := WaterSource.nearest(npc.get_tree(), npc.global_position)
			if source:
				npc.facing = _facing_to(source.water_near(npc.global_position) - npc.global_position)
			_state_filling = true
			_cycles_left = FILL_CYCLES
			_swing()
		GOING_ASIDE:
			if npc.is_walking():
				return
			npc.facing = aside_facing
			_state = DONE
			_carry(null)
			finished.emit()

func _choose() -> void:
	npc.working = false
	if plot.remaining(kind) == 0:
		_go_aside()
		return
	if kind == FarmPlot.WATER and _water_left <= 0:
		_go_fill()
		return
	_cell = plot.claim(kind, npc, npc.global_position, _looks >= LOOKS_BEFORE_NEPHIS)
	if _cell == Vector2i(-1, -1):
		_looks += 1
		rest(LOOK_AGAIN)
		_state = CHOOSING
		return
	_looks = 0
	_state = WALKING
	npc.habit_walk_to(_tile_of(_cell), 3.0, true, WALK_SPEED)

func _swing() -> void:
	npc.working = true
	_work_left = WORK_CYCLE
	_state = WORKING

# To the stream's nearest bank, to fill the can there.
func _go_fill() -> void:
	plot.release_claim(npc)
	npc.working = false
	_state_filling = false
	var source := WaterSource.nearest(npc.get_tree(), npc.global_position)
	if source == null:
		# No water anywhere: a full can, so the work still gets done.
		_water_left = _can().capacity
		_choose()
		return
	_state = TO_WATER
	var parent := npc.get_parent() as Node2D
	npc.habit_walk_to(parent.to_local(source.bank_near(npc.global_position)) / Npc.TILE, 3.0, true, WALK_SPEED)

func _can() -> HeldTool:
	return HeldTool.find(CAN)

static func _facing_to(toward: Vector2) -> String:
	if absf(toward.x) > absf(toward.y):
		return "right" if toward.x > 0 else "left"
	return "down" if toward.y > 0 else "up"

func _go_aside() -> void:
	plot.release_claim(npc)
	npc.working = false
	_state = GOING_ASIDE
	npc.habit_walk_to(aside, 3.0, true, WALK_SPEED)

# A square's middle as a tile in the helper's parent's space, for walking.
func _tile_of(cell: Vector2i) -> Vector2:
	var parent := npc.get_parent() as Node2D
	return parent.to_local(plot.cell_center(cell)) / Npc.TILE

func _carry(tool: HeldTool) -> void:
	var sheet := npc.sprite as Sprite2D
	if sheet:
		ToolLayers.on(sheet).tool = tool
