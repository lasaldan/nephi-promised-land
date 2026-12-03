@tool
extends Node2D

class_name Settlement

# The family's settlement in the promised land, growing chapter by chapter.
# Each child SettlementStage (settlement_stage.gd) holds what one stage adds:
# its own small tile layers (paths, fences, structures) and props (tents, the
# fields and their tools). The land itself (Ground, Freshwater, ...) stays
# outside, always shown.
#
# A chapter on the land picks its stage in setup, after land().activate() and
# before WorldNavigation.rebuild_soon(), so collision and paths match:
#   Settlement.of(land()).show_stage(SETTLEMENT_STAGE)
# The stage follows from the chapter running, so starting at any chapter shows
# the settlement as it was then. A hidden stage's tiles stop colliding and
# leave the navigation, and its scripts stop.
#
# preview_stage is for the editor only: it shows the settlement at that stage
# while painting. It switches the stages' eye icons, which get saved with the
# scene; that is harmless, as the game sets them again from the chapter.

const ALL := -1

## Editor only: show the settlement as at this stage, or -1 for every stage.
@export var preview_stage := ALL:
	set(value):
		preview_stage = maxi(ALL, value)
		refresh_preview()

var stage := 0

func _ready() -> void:
	if Engine.is_editor_hint():
		refresh_preview()
	else:
		show_stage(stage)

# The Settlement under a ChapterContent (or any node above it).
static func of(content: Node) -> Settlement:
	return _find(content)

static func _find(node: Node) -> Settlement:
	for child in node.get_children():
		if child is Settlement:
			return child
		var nested := _find(child)
		if nested:
			return nested
	return null

func show_stage(value: int) -> void:
	stage = maxi(0, value)
	# Collision and navigation only count while the land itself is showing;
	# ChapterContent.activate() turns them on for the visible stages later.
	var land_shown := is_visible_in_tree()
	for child in stages():
		var shown := child.is_shown_at(stage)
		child.visible = shown
		child.process_mode = Node.PROCESS_MODE_INHERIT if shown else Node.PROCESS_MODE_DISABLED
		ChapterContent.set_interaction(child, shown and land_shown)

func stages() -> Array[SettlementStage]:
	var found: Array[SettlementStage] = []
	for child in get_children():
		if child is SettlementStage:
			found.append(child)
	return found

func refresh_preview() -> void:
	if not Engine.is_editor_hint() or not is_inside_tree():
		return
	for child in stages():
		child.visible = preview_stage == ALL or child.is_shown_at(preview_stage)
