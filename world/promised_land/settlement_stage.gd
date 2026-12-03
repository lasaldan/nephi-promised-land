@tool
extends Node2D

class_name SettlementStage

# One step in the settlement's growth, a child of Settlement (settlement.gd).
# Everything under it, tile layers and props alike, shows from from_stage on,
# and goes away again at until_stage when something later replaces it (tents
# making way for houses). Give it only the layers it adds, such as a Paths
# TileMapLayer holding just the new paths; paint over older ground to change it.

## The first settlement stage that shows this. Stages count up from 1; the
## untouched land is stage 0.
@export var from_stage := 1:
	set(value):
		from_stage = maxi(0, value)
		_refresh_preview()

## The stage that takes this away again, or 0 to keep it from then on.
@export var until_stage := 0:
	set(value):
		until_stage = maxi(0, value)
		_refresh_preview()

func is_shown_at(stage: int) -> bool:
	return stage >= from_stage and (until_stage == 0 or stage < until_stage)

func _refresh_preview() -> void:
	if Engine.is_editor_hint() and get_parent() is Settlement:
		(get_parent() as Settlement).refresh_preview()
