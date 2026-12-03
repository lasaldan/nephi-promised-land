extends Resource

class_name HeldTool

# A tool Nephi carries in his hands rather than in the backpack: the hoe and
# the watering can. He holds one at a time (Player.hold_tool()), and
# it is drawn over his sheet frame by frame from two LPC layer sheets, one
# behind him and one in front, cut to the LPC row layout (thrust rows 4-7,
# walk rows 8-11, up/left/down/right). Rows and columns past the sheet show
# no tool, so sitting or praying just puts it out of sight.
#
# Picking it up: a ToolPickup in the world, or StoryChapter.giveTool(id).
# Using it: Use with nothing else in reach goes to whatever ToolUse finds
# under his feet (a FarmPlot for the hoe and the can, a WaterSource to fill
# the can).

## What chapters and tool targets call it, such as &"hoe". giveTool("hoe")
## loads res://world/farming/tools/hoe.tres.
@export var id: StringName
## The layer drawn behind him (LPC "bg").
@export var back_sheet: Texture2D
## The layer drawn over him (LPC "fg").
@export var front_sheet: Texture2D
## Frames across and down in both sheets. 64 px each, like the cast's.
@export var columns := 9
@export var rows := 12
## On the use button while a press would use the tool. Empty shows the hand.
@export var icon: Texture2D
## The work cycle's frames (thrust rows 4-7) to show while it is held, for a
## tool drawn on only some of them: the sheet's frame f shows work_frames[f]
## instead. Each frame it names must name itself (the watering can's
## [0, 1, 4, 4, 4, 5, 5, 5]: lift, tip, pour). Empty for all eight.
@export var work_frames: PackedInt32Array = []
## Uses it holds before it is empty and wants filling again (squares the
## watering can waters). 0 for a tool that never runs out.
@export var capacity := 0
## On the use button where a press would fill it (at the stream).
@export var fill_icon: Texture2D

const FOLDER := "res://world/farming/tools/"

static func find(tool_id: StringName) -> HeldTool:
	var path := FOLDER + String(tool_id) + ".tres"
	if not ResourceLoader.exists(path):
		push_error("No tool '%s' (%s)" % [tool_id, path])
		return null
	return load(path) as HeldTool
