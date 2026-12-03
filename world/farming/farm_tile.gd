extends Node2D

class_name FarmTile

# One 32 px square of a FarmPlot: whether it is tilled, how its earth joins
# the tilled squares around it, and what grows in it. The plot makes these
# itself, one per square, and places each at the middle of its square.
#
# The earth is drawn from terrain.png's tilled block (12,0)-(14,5), an LPC
# terrain set:
#   (12,0)          a lone hole, for a tilled square on its own
#   (12..14, 2..4)  the field's edges and corners, with (13,3) inside
#   (13..14, 0..1)  inside corners, where only a diagonal is still grass
# LPC sets only join in blocks at least two wide, so a square shows as part
# of the field (joined) only once it is in some fully tilled 2x2. The plot
# works that out and calls show_soil().

# Sent when tilled changes, so the plot can redraw the earth around it.
signal soil_changed

const SIZE := 32
const TERRAIN: Texture2D = preload("res://world/tilesets/terrain.png")
# Under the ship's hold (Lower, z -1) and over the land's Ground (z -3).
const SOIL_Z := -2
# Darker while watered.
const WATERED_TINT := Color(0.78, 0.74, 0.74)
# A sown square until it is watered in: turned earth, the same for every crop.
const SPLASH_COLOR := Color(0.55, 0.78, 0.98, 0.95)
const CULTIVATED: Texture2D = preload("res://world/farming/cultivated.tres")

# Which joined neighbours there are, as bits of show_soil's mask.
const N := 1
const E := 2
const S := 4
const W := 8
const NE := 16
const SE := 32
const SW := 64
const NW := 128
const NEIGHBOURS := {
	N: Vector2i(0, -1), E: Vector2i(1, 0), S: Vector2i(0, 1), W: Vector2i(-1, 0),
	NE: Vector2i(1, -1), SE: Vector2i(1, 1), SW: Vector2i(-1, 1), NW: Vector2i(-1, -1),
}

const LONE := Vector2i(12, 0)
const MIDDLE := Vector2i(13, 3)

## Dug with the hoe. The earth shows only while this is on.
@export var tilled := false:
	set(value):
		if value == tilled:
			return
		tilled = value
		_update_soil()
		soil_changed.emit()
## What grows here. Empty for nothing.
@export var crop: Crop:
	set(value):
		crop = value
		_update_plant()
## Which of the crop's pictures shows, 0 the seedling.
@export var stage := 0:
	set(value):
		stage = maxi(0, value)
		_update_plant()
## The seeds have been watered in and come up. Until then a sown square
## shows CULTIVATED, not the crop's pictures.
@export var sprouted := false:
	set(value):
		sprouted = value
		_update_plant()
@export var watered := false:
	set(value):
		watered = value
		_update_soil()
## Picked: the plant shows the crop's harvested picture instead of its stage.
@export var harvested := false:
	set(value):
		harvested = value
		_update_plant()
## The harvest still lying on the square (crop.produce), waiting to be taken.
@export var produce_waiting := false:
	set(value):
		produce_waiting = value
		_update_plant()

# Its square in the plot, (0, 0) the top left.
var cell := Vector2i.ZERO
# Set by the plot through show_soil().
var joined := false
var neighbours := 0

var _soil: Sprite2D
var _plant: Sprite2D
var _produce: Sprite2D
# About half the squares show their plant mirrored, from the turned earth to the
# stubble, so a field is no pattern. A plant keeps its side as it grows.
var _mirrored := randf() < 0.5

func _ready() -> void:
	# The plant sorts with Nephi by its own base (crop.base), not the tile's middle.
	y_sort_enabled = true
	_soil = Sprite2D.new()
	_soil.name = "Soil"
	_soil.texture = TERRAIN
	_soil.region_enabled = true
	_soil.z_as_relative = false
	_soil.z_index = SOIL_Z
	add_child(_soil)
	_plant = Sprite2D.new()
	_plant.name = "Plant"
	_plant.centered = false
	add_child(_plant)
	_produce = Sprite2D.new()
	_produce.name = "Produce"
	_produce.centered = false
	add_child(_produce)
	_update_soil()
	_update_plant()

func show_soil(is_joined: bool, mask: int) -> void:
	joined = is_joined
	neighbours = mask
	_update_soil()

# The cell of terrain.png for a tilled square. mask holds the joined squares
# around it (N, E, ... bits). Two diagonals both grass beside a joined square
# with all four sides joined has no picture in the set; it gets one of the
# two inside corners.
static func soil_cell(is_joined: bool, mask: int) -> Vector2i:
	if not is_joined:
		return LONE
	var n := mask & N != 0
	var e := mask & E != 0
	var s := mask & S != 0
	var w := mask & W != 0
	if not n and not w:
		return Vector2i(12, 2)
	if not n and not e:
		return Vector2i(14, 2)
	if not s and not w:
		return Vector2i(12, 4)
	if not s and not e:
		return Vector2i(14, 4)
	if not n:
		return Vector2i(13, 2)
	if not s:
		return Vector2i(13, 4)
	if not w:
		return Vector2i(12, 3)
	if not e:
		return Vector2i(14, 3)
	if mask & SE == 0:
		return Vector2i(13, 0)
	if mask & SW == 0:
		return Vector2i(14, 0)
	if mask & NE == 0:
		return Vector2i(13, 1)
	if mask & NW == 0:
		return Vector2i(14, 1)
	# The row-5 fills break the furrows up next to the edges, so the middle
	# is always (13,3).
	return MIDDLE

func _update_soil() -> void:
	if _soil == null:
		return
	_soil.visible = tilled
	_soil.region_rect = Rect2(Vector2(soil_cell(joined, neighbours) * SIZE), Vector2(SIZE, SIZE))
	_soil.modulate = WATERED_TINT if watered else Color.WHITE

func _update_plant() -> void:
	if _plant == null:
		return
	var picture: Texture2D = null
	if crop:
		if harvested:
			picture = crop.harvested
		elif sprouted:
			picture = crop.picture(stage)
		else:
			picture = CULTIVATED
	_show_at_base(_plant, picture, crop.base if crop else Vector2.ZERO)
	_plant.flip_h = _mirrored
	var food: Texture2D = crop.produce if crop and harvested and produce_waiting else null
	_show_at_base(_produce, food, crop.produce_base if crop else Vector2.ZERO)

# Positioned at its base, so y-sorting goes by where it stands.
func _show_at_base(sprite: Sprite2D, picture: Texture2D, base: Vector2) -> void:
	sprite.texture = picture
	sprite.visible = picture != null
	if picture:
		var picture_size := picture.get_size()
		sprite.position = base
		sprite.offset = -Vector2(picture_size.x / 2.0, picture_size.y)

# A few drops of water landing on the square, as it is watered.
func splash() -> void:
	var drops := CPUParticles2D.new()
	drops.name = "Splash"
	drops.one_shot = true
	drops.emitting = false
	drops.amount = 16
	drops.lifetime = 0.45
	drops.explosiveness = 0.8
	drops.position = Vector2(0, 8)
	drops.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	drops.emission_rect_extents = Vector2(13, 4)
	drops.direction = Vector2(0, -1)
	drops.spread = 50.0
	drops.initial_velocity_min = 18.0
	drops.initial_velocity_max = 34.0
	drops.gravity = Vector2(0, 140)
	drops.scale_amount_min = 2.0
	drops.scale_amount_max = 3.0
	drops.color = SPLASH_COLOR
	drops.z_as_relative = false
	# Over whoever waters it, or the drops would land unseen behind his feet.
	drops.z_index = 1
	add_child(drops)
	drops.emitting = true
	drops.finished.connect(drops.queue_free)
