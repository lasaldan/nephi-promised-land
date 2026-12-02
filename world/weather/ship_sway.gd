class_name ShipSway
extends Node2D

# Rocks the ship as if it rides over waves in a storm. Put it on the Ship node.
# As a wave passes under, the whole ship rises and falls (heave) and its bow
# tips up and then down (roll, a rotation about the middle of the ship). Roll
# follows the wave's slope, so the ship is steepest halfway up a wave and level
# at the crest and in the trough, like a real hull riding a swell.
#
# The project stretches in canvas_items mode: the window draws the world at its
# own resolution and only scales the art up. So a rotated ship is drawn with
# real screen pixels. Each art pixel becomes a slightly tilted square, still
# crisp (nearest filtering), not blurred. Set style to HEAVE_ONLY to compare
# with plain bobbing.
#
# sea slides it between two swells, Calm and Storm, each with its own roll,
# heave and period. Like the rain it is saved with each chapter.
#
# Whoever stands on the deck (the player, and anything in carry) comes aboard:
# they are moved under decks, so they ride along with the ship and don't float
# while it drops away under them. They stay upright, as if keeping their feet.
# Walking off the ship's tiles, or the ship being hidden or switched off with
# its chapter, puts them back where they came from.
#
# This node does not y-sort; decks does. A y-sort sorts by where things are in
# the sorting node's own coordinates, so with the sort inside the ship, who
# stands in front of whom on deck doesn't change as the ship rolls and turns.
# (When it sorted with the world, two people side by side swapped places as
# the deck tipped.) Out in the world the ship sorts as one, by its origin.
# Once moored for good (moor()) it is still, so it sorts with the world again
# and nobody is carried.
#
# Not a @tool: the sway would move the ship in the editor and get saved into
# the scene. Tweak it while the game runs, in the Remote scene tree.

enum Style { ROLL_AND_HEAVE, HEAVE_ONLY }

@export var style := Style.ROLL_AND_HEAVE
## 0 is the calm swell, 1 the storm, and anything between blends the two.
## Chapters ease it with set_sea() (StoryChapter.setSea()).
@export_range(0.0, 1.0, 0.01) var sea := 0.0:
	set(value):
		sea = clampf(value, 0.0, 1.0)
## Which way the bow points, in degrees off the course, clockwise, about the
## same pivot as the roll. The steering board (ui/activities/steer_board.gd)
## turns it with the wheel, and chapters turn it with set_heading()
## (StoryChapter.setShipHeading()). Saved with each chapter.
@export_range(-10.0, 10.0, 0.1) var heading := 0.0:
	set(value):
		heading = clampf(value, -MAX_HEADING, MAX_HEADING)
## Scales the whole motion on top of sea. 0 holds the ship still.
@export_range(0.0, 3.0, 0.01, "or_greater") var amount := 1.0
## Rise and fall in whole art pixels, the way the rest of the art moves. Off
## is smooth, in screen pixels.
@export var snap_heave := false
## Where the ship pivots, in its own coordinates. Zero picks the middle of
## its tiles.
@export var pivot := Vector2.ZERO
## Others carried with the deck when standing on it. The player always is.
@export var carry: Array[Node2D] = []
## Where everyone aboard is put: the node holding the decks, which y-sorts
## them all together in the ship's own coordinates. Empty: they are only
## moved along with the ship, sorting with the world.
@export var decks: Node2D

# Each end of the sea slider. roll is the steepest the bow tips, in degrees;
# heave how far the ship rises and falls, in art pixels; period the seconds for
# one wave to pass under it.
@export_group("Calm")
@export_range(0.0, 15.0, 0.1) var calm_roll := 2.5
@export_range(0.0, 32.0, 0.5) var calm_heave := 7.5
@export_range(1.0, 20.0, 0.1) var calm_period := 3.0
@export_group("Storm")
@export_range(0.0, 15.0, 0.1) var storm_roll := 3.0
@export_range(0.0, 32.0, 0.5) var storm_heave := 15.0
@export_range(1.0, 20.0, 0.1) var storm_period := 7.0

const GROUP := "ship_sway"
# How far off the course the bow can be turned, either way, in degrees.
const MAX_HEADING := 10.0

## Where the ship rides with the swell taken out, in its parent's
## coordinates. Setting it moves the ship, and on the next physics frame
## whoever stands on deck moves with it, as they do with the sway. A tween
## on it sails the ship (the intro sails it off the shore of Bountiful).
var anchor: Vector2:
	get:
		return _base.origin
	set(value):
		_base.origin = value

var _base: Transform2D
var _pivot: Vector2
# The ship's tiles, in its own coordinates. Who stands inside is carried.
var _bounds: Rect2
var _last: Transform2D
# How far through the wave the ship is, in radians. It advances by the
# current period each frame rather than being worked out from the clock, so
# changing the period slows or quickens the waves without a jump.
var _phase := 0.0
var _phase2 := 1.1
var _tween: Tween
var _heading_tween: Tween
# Everyone who has come aboard into decks, and the node each came from.
var _aboard: Dictionary = {}

func _ready() -> void:
	add_to_group(GROUP)
	_base = transform
	_bounds = _tile_bounds()
	_pivot = pivot if pivot != Vector2.ZERO else _bounds.get_center()
	_last = global_transform
	# No crickets at sea: while the ship is shown, the DayNight keeps them quiet.
	visibility_changed.connect(_tell_sky_at_sea)
	visibility_changed.connect(func() -> void:
		if not is_visible_in_tree():
			_all_ashore.call_deferred())
	_tell_sky_at_sea.call_deferred()

func _exit_tree() -> void:
	for sky in get_tree().get_nodes_in_group(DayNight.GROUP):
		sky.at_sea = false

func _tell_sky_at_sea() -> void:
	if not is_inside_tree():
		return
	for sky in get_tree().get_nodes_in_group(DayNight.GROUP):
		sky.at_sea = is_visible_in_tree() and not moored

# Ease the sea from calm (0) to storm (1) over seconds. 0 seconds switches at
# once.
func set_sea(target: float, seconds := 5.0) -> void:
	if _tween:
		_tween.kill()
	if seconds <= 0.0:
		sea = target
		return
	_tween = create_tween()
	_tween.tween_property(self, "sea", clampf(target, 0.0, 1.0), seconds) \
			.set_trans(Tween.TRANS_SINE)
	await _tween.finished

# Turn the bow to degrees off the course over seconds. 0 seconds turns it at
# once.
func set_heading(degrees: float, seconds := 3.0) -> void:
	if _heading_tween:
		_heading_tween.kill()
	if seconds <= 0.0:
		heading = degrees
		return
	_heading_tween = create_tween()
	_heading_tween.tween_property(self, "heading", clampf(degrees, -MAX_HEADING, MAX_HEADING), seconds) \
			.set_trans(Tween.TRANS_SINE)
	await _heading_tween.finished

# Stop a set_heading() partway, so something else (the wheel) can steer.
func stop_turning() -> void:
	if _heading_tween:
		_heading_tween.kill()
		_heading_tween = null

func roll() -> float:
	return lerpf(calm_roll, storm_roll, sea)

func heave() -> float:
	return lerpf(calm_heave, storm_heave, sea)

func period() -> float:
	return lerpf(calm_period, storm_period, sea)

# In physics frames, so the player's own movement and the deck's agree.
func _physics_process(delta: float) -> void:
	# A second, smaller and quicker wave out of step with the first, so the
	# motion never quite repeats. Each keeps its own phase, so neither jumps
	# when it wraps. height is the sea under the ship, slope its tilt there.
	var step := delta * TAU / period()
	_phase = fmod(_phase + step, TAU)
	_phase2 = fmod(_phase2 + step * 1.73, TAU)
	var height := 0.8 * sin(_phase) + 0.2 * sin(_phase2)
	var slope := 0.8 * cos(_phase) + 0.2 * 1.73 * cos(_phase2)
	slope /= 0.8 + 0.2 * 1.73

	var rise := -heave() * amount * height
	if snap_heave:
		rise = roundf(rise)
	var angle := 0.0
	if style == Style.ROLL_AND_HEAVE:
		angle = deg_to_rad(roll()) * amount * slope
	angle += deg_to_rad(heading)

	var tilt := Transform2D(0.0, _pivot) * Transform2D(angle, Vector2.ZERO) \
			* Transform2D(0.0, -_pivot)
	var next := _base * tilt
	next.origin.y += rise
	transform = next
	_carry()

# Anyone who has stepped onto the deck since last frame is moved by however
# the deck moved, and comes aboard. Those aboard already rode along; anyone
# who has left the ship's tiles goes back ashore.
func _carry() -> void:
	var moved := global_transform * _last.affine_inverse()
	var riders: Array[Node2D] = carry.duplicate()
	for node in get_tree().get_nodes_in_group("player"):
		if node is Node2D and node not in riders:
			riders.append(node)
	for rider in _aboard:
		if rider not in riders:
			riders.append(rider)
	for rider in riders:
		if not is_instance_valid(rider):
			_aboard.erase(rider)
		elif _aboard.has(rider):
			if _bounds.has_point(to_local(rider.global_position)):
				rider.global_rotation = 0.0
			else:
				_go_ashore(rider)
		elif _bounds.has_point(_last.affine_inverse() * rider.global_position):
			rider.global_position = moved * rider.global_position
			_come_aboard(rider)
	_last = global_transform

func _come_aboard(rider: Node2D) -> void:
	if decks == null or rider.get_parent() == decks:
		return
	_aboard[rider] = rider.get_parent()
	rider.reparent(decks)
	rider.global_rotation = 0.0

func _go_ashore(rider: Node2D) -> void:
	var home: Node = _aboard.get(rider)
	_aboard.erase(rider)
	if is_instance_valid(rider) and is_instance_valid(home) and rider.get_parent() != home:
		rider.reparent(home)
		rider.global_rotation = 0.0

func _all_ashore() -> void:
	for rider in _aboard.keys():
		_go_ashore(rider)

# --- Moored for good ---
# Come to rest for the rest of the game (land_arrival: run aground off the
# promised land). No more sway, and nobody is carried: whoever is aboard goes
# back to where they came from (the player to the world), and the ship's own
# y-sort joins the world's (y_sort_enabled), so its decks' tiles sort with
# everyone in the world as if it were any other building. That is only right
# because it no longer rolls: see the y-sort note at the top.

var moored := false

func moor() -> void:
	if moored:
		return
	moored = true
	amount = 0.0
	transform = _base
	_last = global_transform
	set_physics_process(false)
	_all_ashore()
	y_sort_enabled = true
	# Not at sea any more: the crickets may sing ashore.
	_tell_sky_at_sea()

# Afloat again, for a chapter that sails (ShipChapter.setup()).
func refloat() -> void:
	if not moored:
		return
	moored = false
	y_sort_enabled = false
	_last = global_transform
	set_physics_process(true)
	_tell_sky_at_sea()

func _notification(what: int) -> void:
	# The chapter is over: leave the ship level and where it was.
	if what == NOTIFICATION_DISABLED and is_node_ready():
		transform = _base
		_last = global_transform
		# Not while the tree is switching this off: just after.
		_all_ashore.call_deferred()

func _tile_bounds() -> Rect2:
	var bounds := Rect2()
	var found := false
	var to_ship := global_transform.affine_inverse()
	for layer: TileMapLayer in find_children("*", "TileMapLayer", true, false):
		var used := layer.get_used_rect()
		if used.size == Vector2i.ZERO or layer.tile_set == null:
			continue
		var tile := Vector2(layer.tile_set.tile_size)
		var to_layer := to_ship * layer.global_transform
		for corner in [used.position, used.end, Vector2i(used.position.x, used.end.y), Vector2i(used.end.x, used.position.y)]:
			var p: Vector2 = to_layer * (Vector2(corner) * tile)
			if not found:
				bounds = Rect2(p, Vector2.ZERO)
				found = true
			else:
				bounds = bounds.expand(p)
	return bounds
