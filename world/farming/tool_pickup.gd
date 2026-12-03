extends Node2D

class_name ToolPickup

# Where a tool lies until Nephi takes it up (hoe_pickup.tscn,
# watering_can_pickup.tscn). Use beside it puts the tool in his hands
# (Player.hold_tool()). Holding another tool that has its own place
# (another ToolPickup), that one goes back to its place as he takes this one,
# so the tools can lie side by side and he swaps them in one press. Holding
# this one, Use at the same spot lays it back down. Its picture is the Sprite
# child, hidden while he carries the tool.
#
# It is not saved. A chapter that starts with the tool in hand calls
# giveTool(); one that starts with it lying here needs nothing.

## The tool lying here.
@export var tool: HeldTool
## From interact_offset to Nephi's feet, in pixels.
@export var reach := 24.0
## Where reach is measured from, relative to this node.
@export var interact_offset := Vector2.ZERO
## Off: not offered to the use button until a chapter turns it on.
@export var available := true

var _taken := false

func _ready() -> void:
	add_to_group(Interaction.GROUP)

func interact_kind() -> String:
	return "pickup"

func interact_point() -> Vector2:
	return global_position + interact_offset

func interact_reach() -> float:
	return reach

func can_interact() -> bool:
	if not available or tool == null or not is_visible_in_tree():
		return false
	var player := _player()
	if player == null:
		return false
	# Laying it down needs this one in his hands. Taking it needs free hands,
	# or a tool he can put back in its own place.
	if _taken:
		return player.held_tool == tool
	return player.held_tool == null or _place_of(player.held_tool) != null

func interact(player: Node) -> void:
	if _taken:
		if player.held_tool == tool:
			player.put_away_tool()
			set_taken(false)
		return
	var other := _place_of(player.held_tool) if player.held_tool else null
	if other:
		player.put_away_tool()
		other.set_taken(false)
	if player.hold_tool(tool):
		set_taken(true)

func is_taken() -> bool:
	return _taken

# Shows the tool lying here or not, without touching Nephi's hands. giveTool
# and takeTool leave this alone, so a chapter that hands him the tool some
# other way calls this to empty the spot too.
func set_taken(taken: bool) -> void:
	_taken = taken
	var sprite := get_node_or_null("Sprite") as CanvasItem
	if sprite:
		sprite.visible = not taken

# The place a tool he carries was taken from, or null.
func _place_of(held: HeldTool) -> ToolPickup:
	for node in get_tree().get_nodes_in_group(Interaction.GROUP):
		var place := node as ToolPickup
		if place and place != self and place.tool == held and place.is_taken() and place.is_inside_tree():
			return place
	return null

func _player() -> Node:
	return get_tree().get_first_node_in_group("player")
