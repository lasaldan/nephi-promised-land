extends Habit

class_name Dance

# Dance on the spot: a string of moves made from frames already on a
# Universal LPC sheet (arms up from the cast rows, a swing from the slash
# rows, a hop, a turn on the spot), with the whole figure tipping side to side
# from the feet. Each dancer picks their moves at random, so a group never
# moves in step. Mostly faces `facing`, the middle of the circle, turning away
# now and then.
#   laman.set_habit(Dance.new("right"))
#
# The animation tree is off while they dance; stop() (another habit, or
# set_habit(null)) puts it back. hold() does not stop a habit, so before
# directing a dancer, take the habit away first:
#   laman.set_habit(null)
#   laman.go_to(...)
# A dialogue balloon pauses habits, which would freeze a dancer mid-step; turn
# pauses_for_dialogue off on dancers who should keep dancing through one.

# Rows by facing on a 54-row sheet (Npc.SIT_ROWS has the sit rows).
const CAST_ROWS := {"up": 0, "left": 1, "down": 2, "right": 3}
const WALK_ROWS := {"up": 8, "left": 9, "down": 10, "right": 11}
const SLASH_ROWS := {"up": 12, "left": 13, "down": 14, "right": 15}
const JUMP_ROWS := {"up": 26, "left": 27, "down": 28, "right": 29}
const EMOTE_ROWS := {"up": 34, "left": 35, "down": 36, "right": 37}

# Each move: the rows it uses, the frames it steps through (and back, for
# ping-pong), seconds per frame, how many times it repeats, and how far the
# figure tips, in degrees, swinging once per repeat.
const MOVES := {
	"arms_up": {"rows": CAST_ROWS, "frames": [0, 1, 2, 3, 4, 5, 6, 5, 4, 3, 2, 1], "step": 0.07, "times": 2, "tip": 6.0},
	"clap": {"rows": CAST_ROWS, "frames": [3, 4, 5, 4], "step": 0.12, "times": 3, "tip": 4.0},
	"swing": {"rows": SLASH_ROWS, "frames": [0, 1, 2, 3, 4, 5, 4, 3, 2, 1], "step": 0.08, "times": 2, "tip": 8.0},
	"hop": {"rows": JUMP_ROWS, "frames": [0, 1, 2, 3, 4], "step": 0.09, "times": 3, "tip": 3.0},
	"step": {"rows": WALK_ROWS, "frames": [1, 2, 3, 4, 5, 6, 7, 8], "step": 0.09, "times": 2, "tip": 10.0},
	"bow": {"rows": EMOTE_ROWS, "frames": [0, 1, 2, 1], "step": 0.15, "times": 2, "tip": 5.0},
	"spin": {"rows": WALK_ROWS, "frames": [0], "step": 0.13, "times": 8, "tip": 0.0, "turns": true},
}
const SPIN_ORDER: Array[String] = ["down", "right", "up", "left"]

# The middle of the circle, the way they mostly face.
var facing: String
# Seconds between beats is set by the music; moves are timed in steps of it.
var tempo := 1.0

var _move := {}
var _frame_index := 0
var _repeat := 0
var _step_left := 0.0
var _turn := 0
var _move_facing := ""
var _last_move := ""

func _init(face := "down", speed := 1.0) -> void:
	facing = face
	tempo = speed
	fidgets = false

func start() -> void:
	if npc.animation_tree:
		npc.animation_tree.active = false
	npc.facing = ""
	_next_move()

func resume() -> void:
	start()

func stop() -> void:
	var sprite := npc.sprite as Sprite2D
	if sprite:
		sprite.rotation = 0.0
	if npc.animation_tree:
		npc.animation_tree.active = true
	npc.facing = facing

func tick(delta: float) -> void:
	if _move.is_empty():
		_next_move()
	_step_left -= delta * tempo
	_tip()
	if _step_left > 0.0:
		return
	_step_left += _move.step
	_frame_index += 1
	var frames: Array = _move.frames
	if _frame_index >= frames.size():
		_frame_index = 0
		_repeat += 1
		if _move.get("turns", false):
			_turn += 1
		if _repeat >= _move.times:
			_next_move()
			return
	_show()

# Moves this sheet has the rows for, picked at random, never the same twice running.
func _next_move() -> void:
	var sheet := npc.sprite as Sprite2D
	var rows := sheet.vframes if sheet else 0
	var choices: Array[String] = []
	for name in MOVES:
		var highest: int = (MOVES[name].rows.values() as Array).max()
		if highest < rows and name != _last_move:
			choices.append(name)
	if choices.is_empty():
		_move = {}
		return
	_last_move = choices.pick_random()
	_move = MOVES[_last_move]
	_frame_index = 0
	_repeat = 0
	_turn = SPIN_ORDER.find(facing)
	_step_left = _move.step
	# Mostly toward the middle, sometimes to one side.
	_move_facing = facing
	if randf() < 0.3:
		var at := SPIN_ORDER.find(facing)
		_move_facing = SPIN_ORDER[posmod(at + (1 if randf() < 0.5 else -1), 4)]
	_show()

func _show() -> void:
	var sheet := npc.sprite as Sprite2D
	if sheet == null or _move.is_empty():
		return
	var face := _move_facing
	if _move.get("turns", false):
		face = SPIN_ORDER[posmod(_turn, 4)]
	var row: int = _move.rows[face]
	sheet.frame_coords = Vector2i(_move.frames[_frame_index], row)

# Tipping from the feet, once each way per repeat of the move.
func _tip() -> void:
	var sheet := npc.sprite as Sprite2D
	if sheet == null or _move.is_empty():
		return
	var length: float = _move.step * (_move.frames as Array).size()
	var through := clampf((_frame_index * _move.step + (_move.step - _step_left)) / length, 0.0, 1.0)
	var side := 1.0 if _repeat % 2 == 0 else -1.0
	sheet.rotation = deg_to_rad(_move.tip) * sin(PI * through) * side
