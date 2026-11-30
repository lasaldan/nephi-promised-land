class_name StormMess
extends Node2D

# What the storm leaves on the upper deck (ship_storm, ship_loosed,
# ship_tidy): fruit thrown out of the crates at the bow, ropes tossed loose,
# and rainwater pooled on the planks. Instanced under Ship/Upper at the
# Ship's origin, so everything in it is placed in the Ship's pixels. To move
# things about on the deck itself, turn on Editable Children for StormMess in
# world.tscn. Hidden until the storm.
#
#   Fruit/    FruitPickups for the tidying quests, each going in the backpack
#             as its item's name ("Banana", "Apple", "Orange"). Some sit half
#             hidden behind things.
#   Ropes/    loose_rope.tscn Collectables, "Rope".
#   Puddles/  puddle.png sprites, three sizes (frame 0 to 2).
#   RopeCoil  the ropes coiled at the foot of the mast once Nephi puts them
#             there; hidden until then.
#
# Offered one kind at a time: offer("Banana") lets the use button take those.

@onready var _fruit: Node2D = $Fruit
@onready var _ropes: Node2D = $Ropes
@onready var _puddles: Node2D = $Puddles
@onready var _coil: Sprite2D = $RopeCoil

var _drying: Tween

# Everything back where the storm threw it, none of it offered, the ropes
# not yet coiled and the puddles full. Then shows what is asked for.
func strew(fruit := true, ropes := true, puddles := true) -> void:
	for pickup in _all():
		pickup.put_back()
		pickup.collectable = false
	if _drying:
		_drying.kill()
	for puddle in _puddles.get_children():
		(puddle as CanvasItem).modulate.a = 1.0
	_coil.visible = false
	_fruit.visible = fruit
	_ropes.visible = ropes
	_puddles.visible = puddles
	visible = fruit or ropes or puddles

# Out of sight, as before the storm.
func clear() -> void:
	visible = false

# Lets the use button take everything of this item (or nothing, with "").
func offer(item_name: String) -> void:
	for pickup in _all():
		pickup.collectable = item_name != "" and pickup.item.name == item_name

# What of this item is still lying about.
func left(item_name: String) -> Array[Collectable]:
	var found: Array[Collectable] = []
	for pickup in _all():
		if pickup.item.name == item_name and not pickup.is_collected():
			found.append(pickup)
	return found

func coil_ropes() -> void:
	_coil.visible = true

func coil_spot() -> Vector2:
	return _coil.position

# The sun dries the puddles away over seconds.
func dry_puddles(seconds: float) -> void:
	if _drying:
		_drying.kill()
	_drying = create_tween().set_parallel()
	for puddle in _puddles.get_children():
		_drying.tween_property(puddle, "modulate:a", 0.0, seconds * randf_range(0.6, 1.0))

func _all() -> Array[Collectable]:
	var found: Array[Collectable] = []
	for group in [_fruit, _ropes]:
		for node in group.get_children():
			if node is Collectable:
				found.append(node)
	return found
