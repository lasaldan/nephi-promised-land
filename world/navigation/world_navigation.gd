class_name WorldNavigation
extends NavigationRegion2D

# Where people can walk, worked out from the map so nobody has to paint it.
# The walkable area is everything inside bounds (or the used cells of the
# ground layers, when bounds is empty) minus anything solid:
#   - tile collision on the TileMapLayers under GroundLayer
#   - tile collision on the world layer (WORLD_LAYER) of the TileMapLayers
#     in a chapter Set that is showing, such as the promised land's stream,
#     less any cell the layer calls a crossing (BridgedWater under a bridge)
#   - StaticBody2D shapes anywhere under the world that are shown and
#     processing: props in the shown chapter's Set, Collectables not yet
#     taken, and so on
# shrunk by agent_radius so a body never brushes a wall. Characters, being
# CharacterBody2D, are not walls: avoidance (Npc) steers them around each other.
#
# It is rebuilt when a chapter starts (its Set changes what stands where) and
# shortly after a Collectable with a body is taken. Anything else that adds,
# removes, shows or hides something solid should call rebuild_soon(self).
# Building runs on a thread and takes a moment; walks started in between use
# the old area.
#
# To see it while playing: Debug menu > Visible Navigation.

const GROUP := "world_navigation"
# The physics layer people walk on (Player.WORLD_MASK). Deck layers are left
# to the ship.
const WORLD_LAYER := 1

## The walkable area, in world pixels. Empty: the used cells of the ground
## layers, or DEFAULT_BOUNDS when they have none yet, widened to take in the
## tiles of any chapter Set showing out beyond it.
@export var bounds := Rect2()
## Half a body's width. Paths keep this far from walls.
@export var agent_radius := 8.0
## The node whose TileMapLayers are the map.
@export var ground: Node2D
## Seconds to wait after a rebuild_soon(), so several changes at once rebuild once.
@export var settle_seconds := 0.25

const DEFAULT_BOUNDS := Rect2(-2048, -2048, 4096, 4096)

signal rebuilt

var _pending := false
var _building := false

static func rebuild_soon(from: Node) -> void:
	if from.is_inside_tree():
		from.get_tree().call_group(GROUP, "_request")

# Points to walk along from body to target (world pixels), ending at target.
# Just [target] with no navigation, so a caller can always walk the list.
static func path(body: Node2D, target: Vector2) -> PackedVector2Array:
	var map := body.get_world_2d().navigation_map
	if NavigationServer2D.map_get_iteration_id(map) == 0 or NavigationServer2D.map_get_regions(map).is_empty():
		return PackedVector2Array([target])
	var points := NavigationServer2D.map_get_path(map, body.global_position, target, true)
	if points.is_empty():
		return PackedVector2Array([target])
	points.remove_at(0)
	points.append(target)
	return points

func _ready() -> void:
	add_to_group(GROUP)
	rebuild()

func _request() -> void:
	if _pending:
		return
	_pending = true
	await get_tree().create_timer(settle_seconds, false).timeout
	_pending = false
	rebuild()

func rebuild() -> void:
	if _building:
		_request()
		return
	_building = true
	var polygon := NavigationPolygon.new()
	polygon.agent_radius = agent_radius
	polygon.parsed_geometry_type = NavigationPolygon.PARSED_GEOMETRY_STATIC_COLLIDERS
	polygon.source_geometry_mode = NavigationPolygon.SOURCE_GEOMETRY_ROOT_NODE_CHILDREN
	var area := _area()
	polygon.add_outline(PackedVector2Array([area.position, Vector2(area.end.x, area.position.y),
			area.end, Vector2(area.position.x, area.end.y)]))
	var source := NavigationMeshSourceGeometryData2D.new()
	if ground:
		NavigationServer2D.parse_source_geometry_data(polygon, source, ground)
	_add_props(source)
	_add_set_tiles(source)
	NavigationServer2D.bake_from_source_geometry_data_async(polygon, source, func() -> void:
		navigation_polygon = polygon
		_building = false
		rebuilt.emit())

func _area() -> Rect2:
	if bounds.has_area():
		return bounds
	var used := _used_area(ground) if ground else Rect2()
	var area := used if used.has_area() else DEFAULT_BOUNDS
	# A Set placed out beyond that, as the promised land is, while it shows.
	var chapters := get_parent().get_node_or_null("Chapters")
	if chapters:
		for content in chapters.get_children():
			var set := content.get_node_or_null("Set") as Node2D
			if content is ChapterContent and set and set.is_visible_in_tree():
				var shown := _used_area(set)
				if shown.has_area():
					area = area.merge(shown)
	return area

# The used cells of every TileMapLayer under node, in world pixels.
func _used_area(node: Node) -> Rect2:
	var used := Rect2()
	for child in node.find_children("*", "TileMapLayer", true, false):
		var layer := child as TileMapLayer
		var cells := layer.get_used_rect()
		if cells.has_area() and layer.tile_set:
			var size := Vector2(layer.tile_set.tile_size)
			var rect := layer.get_global_transform() * Rect2(Vector2(cells.position) * size, Vector2(cells.size) * size)
			used = rect if not used.has_area() else used.merge(rect)
	return used

# Every StaticBody2D under the world that is in play now, as obstructions.
# Hidden or disabled ones (a Set not showing, a log already taken) are left out.
func _add_props(source: NavigationMeshSourceGeometryData2D) -> void:
	var world := get_parent()
	for node in world.find_children("*", "StaticBody2D", true, false):
		var body := node as StaticBody2D
		if body.is_ancestor_of(self) or (ground and ground.is_ancestor_of(body)):
			continue
		if not body.is_visible_in_tree() or not body.can_process():
			continue
		for child in body.get_children():
			var outline := _outline(child)
			if not outline.is_empty():
				source.add_obstruction_outline(outline)

# Tile collision in each chapter Set that is showing. Only layers that collide
# now count: a hidden SettlementStage's layers have collision turned off.
func _add_set_tiles(source: NavigationMeshSourceGeometryData2D) -> void:
	var chapters := get_parent().get_node_or_null("Chapters")
	if chapters == null:
		return
	for content in chapters.get_children():
		var set := content.get_node_or_null("Set") as Node2D
		if content is ChapterContent and set and set.is_visible_in_tree():
			for layer in set.find_children("*", "TileMapLayer", true, false):
				_add_tile_collision(source, layer as TileMapLayer)

# Alternative tiles that flip or turn a tile are not turned here; the stream
# uses none.
func _add_tile_collision(source: NavigationMeshSourceGeometryData2D, layer: TileMapLayer) -> void:
	if layer.tile_set == null or not layer.collision_enabled or not layer.is_visible_in_tree():
		return
	var physics: Array[int] = []
	for i in layer.tile_set.get_physics_layers_count():
		if layer.tile_set.get_physics_layer_collision_layer(i) & WORLD_LAYER:
			physics.append(i)
	if physics.is_empty():
		return
	var crossings := layer.has_method("is_crossing")
	var xform := layer.get_global_transform()
	for cell in layer.get_used_cells():
		if crossings and layer.is_crossing(cell):
			continue
		var data := layer.get_cell_tile_data(cell)
		if data == null:
			continue
		var at := xform * Transform2D(0.0, layer.map_to_local(cell))
		for i in physics:
			for polygon in data.get_collision_polygons_count(i):
				source.add_obstruction_outline(at * data.get_collision_polygon_points(i, polygon))

func _outline(shape_node: Node) -> PackedVector2Array:
	if shape_node is CollisionPolygon2D and not shape_node.disabled:
		return (shape_node as CollisionPolygon2D).get_global_transform() * (shape_node as CollisionPolygon2D).polygon
	if shape_node is CollisionShape2D and not shape_node.disabled and shape_node.shape:
		var xform := (shape_node as CollisionShape2D).get_global_transform()
		var shape: Shape2D = shape_node.shape
		if shape is RectangleShape2D:
			var half: Vector2 = shape.size / 2.0
			return xform * PackedVector2Array([-half, Vector2(half.x, -half.y), half, Vector2(-half.x, half.y)])
		if shape is CircleShape2D or shape is CapsuleShape2D:
			var radius: float = shape.radius
			var points := PackedVector2Array()
			for i in 12:
				points.append(Vector2.from_angle(TAU * i / 12.0) * radius)
			return xform * points
		if shape is ConvexPolygonShape2D:
			return xform * (shape as ConvexPolygonShape2D).points
	return PackedVector2Array()
