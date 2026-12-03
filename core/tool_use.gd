class_name ToolUse

# Work Nephi does where he stands with Use, when nothing in the Interaction
# group is in reach (people and pickups always come first): the hoe on a
# FarmPlot's grass, seeds from his pack into its tilled squares. Anything in
# GROUP answers these, duck typed like Interaction. worker is the Player, for
# what he holds (held_tool) and carries (seed_crop()); at is his feet.
#   can_work(worker: Node, at: Vector2) -> bool
#   work(worker: Node, at: Vector2) -> void
#   work_icon(worker: Node, at: Vector2) -> Texture2D   on the use button
# Player.use() plays one work cycle and calls work partway through it.

const GROUP := &"tool_targets"

static func target(tree: SceneTree, worker: Node, at: Vector2) -> Node:
	for node in tree.get_nodes_in_group(GROUP):
		if node.is_inside_tree() and node.can_work(worker, at):
			return node
	return null
