extends Habit

class_name PlayMusic

# Sit on the floor with an instrument and play it: a lyre on the lap,
# strummed, or a drum before the knees, struck on the beat. The player nods
# along. The instrument is a sprite added to them, gone again on stop().
#   son.set_habit(PlayMusic.new(PlayMusic.LYRE, "right"))
#   son.set_habit(PlayMusic.new(PlayMusic.DRUM, "down", 0.5))

const LYRE := preload("res://world/props/lyre.png")
const DRUM := preload("res://world/props/drum.png")

# Where each sits on someone sitting on the floor facing that way, from their
# feet, and whether it is behind them.
const PLACES := {
	"lyre": {"down": Vector2(0, -12), "up": Vector2(0, -16), "left": Vector2(-7, -12), "right": Vector2(7, -12)},
	"drum": {"down": Vector2(0, -2), "up": Vector2(0, -18), "left": Vector2(-11, -4), "right": Vector2(11, -4)},
}

var instrument: Texture2D
var facing: String
## Seconds per beat.
var beat: float
## Off: they stop and sit still with it, as when someone comes to complain.
var playing := true

var _sprite: Sprite2D
var _time := 0.0

func _init(what: Texture2D = LYRE, face := "down", beat_seconds := 0.45) -> void:
	instrument = what
	facing = face
	beat = beat_seconds
	fidgets = false

func start() -> void:
	npc.pose(Npc.SIT_FLOOR, facing, true)
	if _sprite == null:
		_sprite = Sprite2D.new()
		_sprite.name = "Instrument"
		_sprite.texture = instrument
		# Bottom middle on the spot, so it tips from where it rests.
		_sprite.offset = Vector2(0, -instrument.get_height() / 2.0)
		npc.add_child(_sprite)
	var spot: Vector2 = PLACES["drum" if instrument == DRUM else "lyre"][facing]
	_sprite.position = spot
	_sprite.flip_h = facing == "left"
	# The person y-sorts their children: behind them while they face away.
	_sprite.z_index = -1 if facing == "up" else 0
	_time = 0.0

func resume() -> void:
	start()

func stop() -> void:
	if is_instance_valid(_sprite):
		_sprite.queue_free()
	_sprite = null
	var sheet := npc.sprite as Sprite2D
	if sheet:
		sheet.offset.y = -23.0
	npc.clear_pose()

func tick(delta: float) -> void:
	if _sprite == null:
		return
	if not playing:
		_sprite.rotation = 0.0
		_sprite.scale = Vector2.ONE
		var still := npc.sprite as Sprite2D
		if still:
			still.offset.y = -23.0
		return
	_time += delta
	var in_beat := fposmod(_time, beat) / beat
	var sheet := npc.sprite as Sprite2D
	# A nod on every beat.
	if sheet:
		sheet.offset.y = -23.0 + (1.0 if in_beat < 0.35 else 0.0)
	if instrument == DRUM:
		# Struck: squashed for a moment, then back.
		var hit := 1.0 - clampf(in_beat / 0.3, 0.0, 1.0)
		_sprite.scale = Vector2(1.0 + 0.08 * hit, 1.0 - 0.1 * hit)
	else:
		# Strummed: rocked a little, back and forth across two beats.
		_sprite.rotation = deg_to_rad(5.0) * sin(_time * PI / beat)
