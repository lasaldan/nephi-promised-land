extends TileMapLayer

class_name BridgedWater

# Water you can't walk into (its tiles' collision in coast.tres: the stream's
# copied from the ship game, the surf's traced where the water stays as the
# waves draw back), except where a bridge spans it. Water cells whose middle
# lies under a bridge lose their collision while playing. A bridge is:
#   - a tile on one of the bridges layers with the tileset's "bridge" custom
#     data set (the forest_village bridge decks), so painting a bridge over a
#     stream makes a crossing with nothing else to mark, or
#   - any tile of a TileMapLayer in the group LAYER_GROUP while it is enabled
#     and showing: the ship's gangplank (Ship/Decks/Upper/Plank in world.tscn),
#     run out over the surf. It moves with the ship, so the crossings follow
#     it, a moment behind.
# The open sea has no collision at all, so the ship can sail and moor on it.
#
# WorldNavigation asks is_crossing() too, so paths go over the bridges.

const BRIDGE := "bridge"
const LAYER_GROUP := &"bridge_layers"
# The least seconds between rechecks while a bridge layer moves.
const RECHECK_SECONDS := 0.1

## Layers whose bridge tiles make crossings over this water, such as Structures.
@export var bridges: Array[TileMapLayer] = []

var _crossings: Dictionary = {}
var _found := false
var _layers_seen: Array = []
var _since_check := 0.0

func _physics_process(delta: float) -> void:
	_since_check += delta
	if _since_check < RECHECK_SECONDS or not is_visible_in_tree():
		return
	_since_check = 0.0
	var seen := _bridge_layers_now()
	if seen != _layers_seen:
		_layers_seen = seen
		refresh_crossings()

# Which bridge layers lie where: only those enabled and showing, so the ship
# rocking at sea with its plank stowed changes nothing.
func _bridge_layers_now() -> Array:
	var seen := []
	if not is_inside_tree():
		return seen
	for node in get_tree().get_nodes_in_group(LAYER_GROUP):
		var layer := node as TileMapLayer
		if layer and layer.enabled and layer.is_visible_in_tree():
			seen.append([layer.get_instance_id(), layer.global_transform])
	return seen

func is_crossing(cell: Vector2i) -> bool:
	if not _found:
		_find_crossings()
	return _crossings.has(cell)

# After painting or removing a bridge while playing.
func refresh_crossings() -> void:
	_found = false
	notify_runtime_tile_data_update()

func _use_tile_data_runtime_update(coords: Vector2i) -> bool:
	return is_crossing(coords)

func _tile_data_runtime_update(_coords: Vector2i, tile_data: TileData) -> void:
	for physics_layer in tile_set.get_physics_layers_count():
		tile_data.set_collision_polygons_count(physics_layer, 0)

func _find_crossings() -> void:
	_found = true
	_crossings.clear()
	if tile_set == null:
		return
	for layer in bridges:
		if layer == null or layer.tile_set == null or layer.tile_set.get_custom_data_layer_by_name(BRIDGE) == -1:
			continue
		for cell in layer.get_used_cells():
			var data := layer.get_cell_tile_data(cell)
			if data == null or not data.get_custom_data(BRIDGE):
				continue
			_add_crossing(_drawn_rect(layer, cell, data))
	if not is_inside_tree():
		return
	for node in get_tree().get_nodes_in_group(LAYER_GROUP):
		var layer := node as TileMapLayer
		if layer == null or layer.tile_set == null or not layer.enabled or not layer.is_visible_in_tree():
			continue
		for cell in layer.get_used_cells():
			var data := layer.get_cell_tile_data(cell)
			if data:
				_add_crossing(_drawn_rect(layer, cell, data))

# Where the bridge tile is drawn, in this layer's local pixels.
func _drawn_rect(layer: TileMapLayer, cell: Vector2i, data: TileData) -> Rect2:
	var source := layer.tile_set.get_source(layer.get_cell_source_id(cell)) as TileSetAtlasSource
	var tiles := source.get_tile_size_in_atlas(layer.get_cell_atlas_coords(cell)) if source else Vector2i.ONE
	var size := Vector2(tiles * layer.tile_set.tile_size)
	# A texture_origin moves the picture the other way.
	var middle := layer.map_to_local(cell) - Vector2(data.texture_origin)
	var global_rect := layer.get_global_transform() * Rect2(middle - size / 2.0, size)
	return get_global_transform().affine_inverse() * global_rect

# Each water cell whose middle is well inside the bridge, not on its edge.
func _add_crossing(rect: Rect2) -> void:
	var inside := rect.grow(-1.0)
	var first := local_to_map(rect.position)
	var last := local_to_map(rect.end)
	for y in range(first.y, last.y + 1):
		for x in range(first.x, last.x + 1):
			var cell := Vector2i(x, y)
			if get_cell_source_id(cell) != -1 and inside.has_point(map_to_local(cell)):
				_crossings[cell] = true
