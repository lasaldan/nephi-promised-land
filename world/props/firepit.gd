class_name Firepit
extends Node2D

# A ring of stones for a campfire (world/props/firepit.tscn): ash in the ring
# while it is out, the flames of forest_village.png's fire tile (4,8) over it
# while it burns, with a CampfireLight and the crackle (FireSound).
#
# The node is the middle of the ring, where it stands on the ground and
# y-sorts with the people around it. A small StaticBody2D keeps walkers out
# of the fire.
#
# While a chapter offers it (lightable), Nephi lights it with the use button,
# striking his fire stones (from the ship's hold), like a ShipLantern: the
# hand icon shows, the whoosh plays and it burns. Chapters can also light it
# outright, silently: firepit.lit = true.
#   firepit.lightable = true
#   await firepit.lit_up

signal lit_up

## Burning: flames, light and crackle.
@export var lit := false:
	set(value):
		lit = value
		if is_node_ready():
			_refresh()
## From the middle of the ring to Nephi, in pixels, for lighting it.
@export var reach := 36.0

## Set by a chapter while Nephi may light it with the use button.
var lightable := false

@onready var _ash: CanvasItem = $Ash
@onready var _flames: AnimatedSprite2D = $Flames
@onready var _light: Node2D = $CampfireLight
@onready var _crackle: FireSound = $Crackle

func _ready() -> void:
	add_to_group(Interaction.GROUP)
	_refresh()

func _refresh() -> void:
	_ash.visible = not lit
	_flames.visible = lit
	_light.visible = lit
	_crackle.visible = lit
	if lit:
		_flames.play()
	else:
		_flames.stop()

func light() -> void:
	if lit:
		return
	lit = true
	_crackle.ignite()
	lit_up.emit()

# The crackle down to nothing over seconds while the fire still burns, for a
# night that ends on the black.
func hush(seconds: float) -> void:
	await _crackle.fade_out(seconds)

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
	light()
