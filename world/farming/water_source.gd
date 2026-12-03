extends Node2D

class_name WaterSource

# Fresh water to fill the watering can from: every cell of a TileMapLayer
# (the PromisedLand's Freshwater stream). Use on the bank, holding a can that
# is not full (HeldTool.capacity), fills it (ToolUse). Helpers going to fill
# theirs walk to bank_near().
#   WaterSource.nearest(get_tree(), npc.global_position)

const GROUP := &"water_sources"
# Rings of cells looked through for the nearest water, beyond the cell
# underfoot.
const RINGS := 40
const NONE := Vector2i(-9999, -9999)

## The water. Every cell with a tile in it counts.
@export var water: TileMapLayer
## How near Nephi's feet come to the water to fill the can, in pixels.
@export var reach := 22.0

func _ready() -> void:
	if Engine.is_editor_hint():
		return
	add_to_group(ToolUse.GROUP)
	add_to_group(GROUP)

# The source with water nearest a point, or null.
static func nearest(tree: SceneTree, from: Vector2) -> WaterSource:
	var best: WaterSource = null
	var best_distance := INF
	for node in tree.get_nodes_in_group(GROUP):
		var source := node as WaterSource
		if source == null or not source.is_visible_in_tree():
			continue
		var distance := source.distance_to_water(from)
		if distance < best_distance:
			best_distance = distance
			best = source
	return best

# Pixels from a point in the world to the nearest water (0 in it), INF with
# none within rings cells.
func distance_to_water(from: Vector2, rings := RINGS) -> float:
	var cell := _nearest_cell(from, rings)
	if cell == NONE:
		return INF
	var rect := _cell_rect(cell)
	return from.distance_to(from.clamp(rect.position, rect.end))

# The middle of the water cell nearest a point, in the world.
func water_near(from: Vector2) -> Vector2:
	var cell := _nearest_cell(from)
	return _cell_rect(cell).get_center() if cell != NONE else from

# Somewhere to stand to fill a can, near from: the walkable point nearest the
# water nearest from (the navigation map's), or the water itself with no map.
func bank_near(from: Vector2) -> Vector2:
	var at := water_near(from)
	var map := get_world_2d().navigation_map
	if NavigationServer2D.map_get_iteration_id(map) > 0:
		return NavigationServer2D.map_get_closest_point(map, at)
	return at

func is_near(at: Vector2) -> bool:
	return distance_to_water(at, 2) <= reach

# --- Filling the can (ToolUse) ---

func can_work(worker: Node, at: Vector2) -> bool:
	if not is_visible_in_tree() or water == null:
		return false
	var tool: HeldTool = worker.get("held_tool")
	if tool == null or tool.capacity <= 0:
		return false
	var water_left: int = worker.get("water_left") if worker.get("water_left") != null else 0
	return water_left < tool.capacity and is_near(at)

func work(worker: Node, at: Vector2) -> void:
	if can_work(worker, at):
		worker.fill_water()

func work_icon(worker: Node, _at: Vector2) -> Texture2D:
	var tool: HeldTool = worker.get("held_tool")
	return tool.fill_icon if tool else null

# --- The cells ---

func _nearest_cell(from: Vector2, rings := RINGS) -> Vector2i:
	if water == null:
		return NONE
	var center := water.local_to_map(water.to_local(from))
	# Out from the cell underfoot, ring by ring.
	for radius in rings + 1:
		var best := NONE
		var best_distance := INF
		for dy in range(-radius, radius + 1):
			for dx in range(-radius, radius + 1):
				if maxi(absi(dx), absi(dy)) != radius:
					continue
				var cell := center + Vector2i(dx, dy)
				if water.get_cell_source_id(cell) == -1:
					continue
				var distance := _cell_rect(cell).get_center().distance_squared_to(from)
				if distance < best_distance:
					best_distance = distance
					best = cell
		if best != NONE:
			return best
	return NONE

func _cell_rect(cell: Vector2i) -> Rect2:
	var size := Vector2(water.tile_set.tile_size)
	var top_left := water.to_global(water.map_to_local(cell) - size / 2.0)
	return Rect2(top_left, size)
