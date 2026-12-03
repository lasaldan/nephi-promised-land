extends Node2D

class_name FieldGlow

# A soft light over a FarmPlot, slowly pulsing, to show a field to work:
# FarmPlot.glowing turns it on. It lies over the grass and the tilled earth
# (FarmTile.SOIL_Z) and under the plants and people. Every glow pulses in
# step, from the clock, so the fields lit together breathe together.

const COLOR := Color(1.0, 0.96, 0.72)
# The fill's alpha, low to high, and the edge's.
const FILL := Vector2(0.05, 0.2)
const EDGE := Vector2(0.25, 0.6)
const PULSE_SECONDS := 1.6

var size := Vector2.ZERO

func _ready() -> void:
	z_as_relative = false
	z_index = FarmTile.SOIL_Z
	# Sorts after every square's soil: this node sits at the plot's bottom
	# edge and draws upward.
	position = Vector2(0, size.y)

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	var phase := Time.get_ticks_msec() / 1000.0 / PULSE_SECONDS * TAU
	var t := 0.5 - 0.5 * cos(phase)
	var area := Rect2(Vector2(0, -size.y), size)
	draw_rect(area, Color(COLOR, lerpf(FILL.x, FILL.y, t)))
	draw_rect(area.grow(-0.5), Color(COLOR, lerpf(EDGE.x, EDGE.y, t)), false, 1.0)
