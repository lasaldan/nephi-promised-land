extends Habit

class_name Carry

# Unloading the ship, back and forth: up the gangplank to a SackPile on the
# deck, a sack on the back (ToolLayers, "sack" or for the women
# "sack_women"), down again and across the land to a SackPile at the camp,
# the sack set down there, and back for the next. The land between is walked
# along the navigation; the plank and the deck, which it does not cover, in
# straight lines (aboard, foot, head: world pixels, the plank's foot on the
# sand, its head at the rail, and where they stand to take a sack, beside the
# deck's heap).
#
# finish() sends them in from the next safe point: empty-handed, back down
# the plank and stopping at its foot; carrying a sack, once it is set down at
# the camp. Then finished is sent, for the chapter to give them their next
# habit.
#   var carry := Carry.new(deck_pile, camp_pile, foot, head, aboard)
#   sam.set_habit(carry)
#   carry.finished.connect(func(): sam.set_habit(Station.new(...)))
#   carry.finish()

signal finished

# Their pace (Npc.walk_speed units): brisk, as on the fields.
const WALK_SPEED := 3.5
# Seconds bent over a heap, taking or leaving a sack: one work cycle.
const WORK_CYCLE := 0.8
# Seconds a walk may make no headway before it gives up. Straight legs are
# then finished by putting them on the point; land legs are tried again.
const STUCK_SECONDS := 2.0
const LAND_TRIES := 3

enum { WAITING, WALKING, TAKING, LEAVING, DONE }

var deck_pile: SackPile
var camp_pile: SackPile
# World pixels.
var foot: Vector2
var head: Vector2
var aboard: Vector2

var _state := WALKING
# The legs still to walk: {"at": world pixels, "straight": bool, "plank": bool}.
var _legs: Array[Dictionary] = []
var _carrying := false
var _finishing := false
var _tries := 0
var _work_left := 0.0
# Where the heap is from where they stand, for facing it.
var _pile_at := Vector2.ZERO

# carrying: they start with a sack, on their way to the camp. wait: seconds
# they stand first, so a crowd set to carry at once sets off in turn.
func _init(from_pile: SackPile, to_pile: SackPile, plank_foot: Vector2, plank_head: Vector2, aboard_spot: Vector2, carrying := false, wait := 0.0) -> void:
	deck_pile = from_pile
	camp_pile = to_pile
	foot = plank_foot
	head = plank_head
	aboard = aboard_spot
	_carrying = carrying
	_wait = wait
	fidgets = false

var _wait := 0.0

func start() -> void:
	_show_sack(_carrying)
	if _wait > 0.0:
		_state = WAITING
		rest(_wait)
	else:
		_set_off()

func _set_off() -> void:
	if _carrying:
		_to_camp(_on_deck())
	else:
		_to_ship()

func resume() -> void:
	# A hold or a balloon stopped the walk: take up the same leg again.
	if _state == WALKING:
		_walk_leg()
	elif _state == TAKING or _state == LEAVING:
		_work()

func stop() -> void:
	npc.working = false
	npc.habit_walks_navigate = true
	npc.z_index = 0
	_show_sack(false)

func is_done() -> bool:
	return _state == DONE

func is_carrying() -> bool:
	return _carrying

# In from the next safe point (see the top).
func finish() -> void:
	if _finishing or _state == DONE:
		return
	_finishing = true
	# Carrying, or already taking one at the deck's heap: set it down first.
	if _carrying or _state == LEAVING:
		return
	# On the way out to the ship: turn back now.
	if _state == WAITING or _legs.is_empty() or _legs[0].at == foot and not _legs[0].straight:
		# Still on the land.
		_done()
		return
	var back: Array[Dictionary] = []
	if _legs[0].at == aboard:
		back.append({"at": head, "straight": true, "plank": false})
	back.append({"at": foot, "straight": true, "plank": true})
	_legs = back
	_state = WALKING
	_walk_leg()

func tick(delta: float) -> void:
	match _state:
		WAITING:
			if resting(delta):
				return
			_set_off()
		WALKING:
			if npc.is_walking():
				return
			var leg: Dictionary = _legs[0]
			if not npc.last_walk_reached and npc.global_position.distance_to(leg.at) > 6.0:
				if leg.straight or _tries >= LAND_TRIES:
					npc.global_position = leg.at
				else:
					_tries += 1
					_walk_leg()
					return
			_legs.pop_front()
			_tries = 0
			npc.z_index = 0
			if not _legs.is_empty():
				_walk_leg()
				return
			_arrived()
		TAKING, LEAVING:
			_work_left -= delta
			if _work_left > 0.0:
				return
			npc.working = false
			if _state == TAKING:
				_show_sack(true)
				_to_camp(true)
			else:
				camp_pile.add_one()
				if _finishing:
					_done()
				else:
					_to_ship()

func _arrived() -> void:
	if _finishing and not _carrying:
		_done()
		return
	if _carrying:
		_state = LEAVING
		_pile_at = camp_pile.global_position
		_carrying = false
		_show_sack(false)
	else:
		if not deck_pile.take_one():
			# Nothing left aboard: in to the camp empty-handed.
			_finishing = true
			_to_camp(true)
			return
		_state = TAKING
		_pile_at = deck_pile.global_position
		_carrying = true
	_work()

func _work() -> void:
	npc.facing = Npc.facing_for(_pile_at - npc.global_position)
	npc.working = true
	_work_left = WORK_CYCLE

func _to_ship() -> void:
	_legs = [
		{"at": foot, "straight": false, "plank": false},
		{"at": head, "straight": true, "plank": true},
		{"at": aboard + Vector2(randf_range(-6.0, 6.0), randf_range(-4.0, 4.0)), "straight": true, "plank": false},
	]
	_state = WALKING
	_walk_leg()

# from_deck: they stand aboard, so down the plank first.
func _to_camp(from_deck: bool) -> void:
	_legs = []
	if from_deck:
		_legs.append({"at": head, "straight": true, "plank": false})
		_legs.append({"at": foot, "straight": true, "plank": true})
	_legs.append({"at": camp_pile.spot_for_helper(), "straight": false, "plank": false})
	_state = WALKING
	_walk_leg()

func _walk_leg() -> void:
	var leg: Dictionary = _legs[0]
	npc.habit_walks_navigate = not leg.straight
	# The plank is one piece, sorted where its middle is: drawn over it.
	npc.z_index = 1 if leg.plank else 0
	var parent := npc.get_parent() as Node2D
	npc.habit_walk_to(parent.to_local(leg.at) / Npc.TILE, STUCK_SECONDS, true, WALK_SPEED)

func _done() -> void:
	npc.working = false
	npc.habit_walks_navigate = true
	npc.z_index = 0
	_state = DONE
	_legs.clear()
	finished.emit()

# Aboard, or on the plank: north of its foot, between it and the heap.
func _on_deck() -> bool:
	return npc.global_position.y > foot.y + 8.0

func _show_sack(shown: bool) -> void:
	var sheet := npc.sprite as Sprite2D
	if sheet == null:
		return
	var sack: HeldTool = null
	if shown:
		sack = HeldTool.find(&"sack_women" if Cast.is_woman(Cast.name_of(npc)) else &"sack")
	ToolLayers.on(sheet).tool = sack
