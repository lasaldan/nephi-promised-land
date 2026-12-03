extends Habit

class_name LookAbout

# Stand in place taking in the view: every so often turn to look another way,
# chosen from directions (a direction listed twice comes up twice as often).
# Unlike Idle, they never turn to a way not listed, so a crowd looking at the
# land does not turn round to stare back at the sea. Pauses come from the
# character's pause range.
#   lehi.set_habit(LookAbout.new(["up", "up", "left", "right"]))

var directions: Array[String] = []

func _init(looks: Array[String] = ["up", "up", "left", "right"]) -> void:
	directions = looks
	fidgets = false

func start() -> void:
	if not directions.has(npc.facing):
		npc.facing = directions[0]
	# The first look comes sooner than a full pause, and differs per person.
	rest(randf_range(0.5, npc.random_pause()))

func tick(delta: float) -> void:
	if resting(delta):
		return
	var others := directions.filter(func(d: String) -> bool: return d != npc.facing)
	if not others.is_empty():
		npc.facing = others.pick_random()
	rest()
