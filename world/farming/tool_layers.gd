extends Node

class_name ToolLayers

# A held tool (HeldTool) drawn over an LPC character: two Sprite2Ds under
# their sheet, ToolBack behind it and ToolFront over it, showing the frame the
# sheet shows. Nephi and the cast use the same LPC rows, so the same hoe fits
# both.
#   ToolLayers.on(sprite).tool = HeldTool.find(&"hoe")
#   ToolLayers.on(sprite).tool = null

const NODE_NAME := "ToolLayers"
# The LPC thrust rows, the work cycle.
const WORK_ROWS := Vector2i(4, 7)

## The tool drawn, or null for none.
var tool: HeldTool:
	set(value):
		tool = value
		_dress()

var _sheet: Sprite2D
var _back: Sprite2D
var _front: Sprite2D

# The layers on a sheet, made the first time they are asked for.
static func on(sheet: Sprite2D) -> ToolLayers:
	var layers := sheet.get_node_or_null(NODE_NAME) as ToolLayers
	if layers == null:
		layers = ToolLayers.new()
		layers.name = NODE_NAME
		layers._attach(sheet)
	return layers

func _attach(sheet: Sprite2D) -> void:
	_sheet = sheet
	_back = Sprite2D.new()
	_back.name = "ToolBack"
	_back.show_behind_parent = true
	_front = Sprite2D.new()
	_front.name = "ToolFront"
	for layer in [_back, _front]:
		layer.offset = sheet.offset
		layer.visible = false
		sheet.add_child(layer)
	sheet.add_child(self)
	# The AnimationPlayer, a pose and stretch_forth_hand all set frame or
	# frame_coords, and either way this signal follows.
	sheet.frame_changed.connect(_follow)

func _dress() -> void:
	if _sheet == null:
		return
	if tool:
		_back.texture = tool.back_sheet
		_front.texture = tool.front_sheet
		for layer in [_back, _front]:
			layer.hframes = tool.columns
			layer.vframes = tool.rows
	_follow()

# The tool's frame is the sheet's. Frames past the tool's sheets (sitting,
# praying) show no tool. A tool drawn on only some work frames
# (HeldTool.work_frames) moves the sheet onto those, and the frame_changed
# that sends lands here again on a frame already right.
func _follow() -> void:
	var coords := _sheet.frame_coords
	if tool and not tool.work_frames.is_empty() and coords.y >= WORK_ROWS.x and coords.y <= WORK_ROWS.y \
			and coords.x < tool.work_frames.size() and tool.work_frames[coords.x] != coords.x:
		_sheet.frame_coords = Vector2i(tool.work_frames[coords.x], coords.y)
		return
	var shown := tool != null and coords.x < tool.columns and coords.y < tool.rows
	for layer in [_back, _front]:
		layer.visible = shown
		layer.flip_h = _sheet.flip_h
		if shown:
			layer.frame_coords = coords
