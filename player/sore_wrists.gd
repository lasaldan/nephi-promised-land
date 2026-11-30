class_name SoreWrists
extends Sprite2D

# Red, swollen wrists where the cords were (1 Nephi 18:15), drawn over
# Nephi's own sprite in step with it: player/sore_wrists.png has a blush for
# each frame of his sheet (made by tools/ship_props/storm_mess.py), and this
# shows whichever frame he shows.
#   var wrists := SoreWrists.show_on(getPlayer())
#   await wrists.redden()
#   ...
#   await wrists.heal(30.0)

const TEXTURE := preload("res://player/sore_wrists.png")
const NODE_NAME := "SoreWrists"

var _body: Sprite2D

# His, already there or put on him now (faded out: redden() shows it).
static func show_on(player: Node2D) -> SoreWrists:
	var body := player.get_node("Sprite2D") as Sprite2D
	var wrists := body.get_node_or_null(NODE_NAME) as SoreWrists
	if wrists == null:
		wrists = SoreWrists.new()
		wrists.name = NODE_NAME
		wrists.modulate.a = 0.0
		body.add_child(wrists)
	return wrists

# Gone, if he has them.
static func clear_from(player: Node2D) -> void:
	var wrists := player.get_node("Sprite2D").get_node_or_null(NODE_NAME)
	if wrists:
		wrists.queue_free()

func _ready() -> void:
	_body = get_parent() as Sprite2D
	texture = TEXTURE
	hframes = _body.hframes
	vframes = _body.vframes
	centered = _body.centered
	# A child of his sprite: its position and offset already carry it, so
	# only the offset is copied, to line the frames up.
	offset = _body.offset

func _process(_delta: float) -> void:
	frame = _body.frame
	flip_h = _body.flip_h

func redden(seconds := 1.5) -> void:
	await _fade_to(1.0, seconds)

# Fades, then gone.
func heal(seconds := 20.0) -> void:
	await _fade_to(0.0, seconds)
	queue_free()

func _fade_to(alpha: float, seconds: float) -> void:
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", alpha, seconds)
	await tween.finished
