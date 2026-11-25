class_name ShipLantern
extends Node2D

# An iron lantern hanging from the arm of a wooden post on the upper deck
# (world/props/ship_lantern.png, made by tools/ship_props/gen.py). Dark until
# it is lit, then its panes glow and its light (a FlickerLight) wavers.
#
# The node is the foot of the post, where it stands on the deck and y-sorts
# with the people walking past. The lantern hangs to the right of the post;
# flip hangs it to the left.
#
# While a chapter offers it (lightable), Nephi lights it with the use button,
# striking his fire stones: the hand icon shows, he reaches out, the strike's
# whoosh plays (audio/sfx/fire_start.ogg, from lighting the forge in
# nephi_builds_a_ship) and it is lit. Chapters can also light it outright,
# silently: lantern.lit = true.

signal lit_up

const STRIKE_SOUND := preload("res://audio/sfx/fire_start.ogg")

const FRAME_UNLIT := 0
const FRAMES_LIT := [1, 2, 3]

## Lit: panes glowing and the light on.
@export var lit := false:
	set(value):
		lit = value
		if is_node_ready():
			_refresh()
## The lantern hangs to the left of the post instead of the right.
@export var flip := false:
	set(value):
		flip = value
		if is_node_ready():
			_place()
## Shortest and longest time a flame shape holds, in seconds.
@export var frame_seconds := Vector2(0.12, 0.3)
## From the foot of its post to Nephi, in pixels, for lighting it.
@export var reach := 40.0

## Set by a chapter while Nephi may light it with the use button.
var lightable := false

@onready var _sprite: Sprite2D = $Sprite
@onready var _glow: PointLight2D = $Glow
@onready var _core: PointLight2D = $Core

var _wait := 0.0
var _strike := AudioStreamPlayer2D.new()

func _ready() -> void:
	add_to_group(Interaction.GROUP)
	_strike.stream = STRIKE_SOUND
	_strike.bus = GameSettings.SFX
	add_child(_strike)
	_place()
	_refresh()

# The post's foot is (1, 50) of its 16x51 frame, the lantern's middle (11, 11).
func _place() -> void:
	_sprite.flip_h = flip
	_sprite.offset = Vector2(-14 if flip else -1, -51)
	var middle := Vector2(-10 if flip else 10, -40)
	_glow.position = middle
	_core.position = middle

func _refresh() -> void:
	_glow.enabled = lit
	_core.enabled = lit
	_sprite.frame = FRAMES_LIT.pick_random() if lit else FRAME_UNLIT

func _process(delta: float) -> void:
	if not lit:
		return
	_wait -= delta
	if _wait > 0.0:
		return
	_wait = randf_range(frame_seconds.x, frame_seconds.y)
	# Never the same shape twice running, so every change shows.
	var others := FRAMES_LIT.filter(func(f: int) -> bool: return f != _sprite.frame)
	_sprite.frame = others.pick_random()

func light() -> void:
	if lit:
		return
	lit = true
	lit_up.emit()

# --- Interaction (core/interaction.gd) ---

func interact_kind() -> String:
	return "pickup"

func interact_point() -> Vector2:
	return global_position

func interact_reach() -> float:
	return reach

func can_interact() -> bool:
	return lightable and not lit and is_visible_in_tree()

func interact(_player: Node) -> void:
	_strike.global_position = _glow.global_position
	_strike.play()
	light()
