class_name MastBonds
extends Sprite2D

# The cords Laman and Lemuel bind Nephi with (1 Nephi 18:11): turns round his
# arms and chest and round his ankles (world/props/bound_ropes.png, made by
# tools/ship_props/gen.py). Drawn for a man standing facing down with the mast
# behind him. Put it on him; it draws over him.
#   var bonds := MastBonds.bind(getPlayer())
#   await bonds.tighten()
#   ...
#   await bonds.loosen()
# A later chapter that opens with him still bound puts them on already tight:
#   MastBonds.tied(getPlayer())

const TEXTURE := preload("res://world/props/bound_ropes.png")
# The cords' pixel (14, 28) is his feet.
const FEET := Vector2(14, 28)

static func bind(who: Node2D) -> MastBonds:
	var bonds := MastBonds.new()
	bonds.name = "MastBonds"
	who.add_child(bonds)
	return bonds

# Already bound fast: the cords he has on, or new ones, all showing.
static func tied(who: Node2D) -> MastBonds:
	var bonds := who.get_node_or_null("MastBonds") as MastBonds
	if bonds == null or bonds.is_queued_for_deletion():
		bonds = bind(who)
	bonds._tight = true
	if bonds.is_node_ready():
		bonds._show_tight()
	return bonds

# Off him at once, if he has them.
static func untie(who: Node2D) -> void:
	var bonds := who.get_node_or_null("MastBonds")
	if bonds:
		bonds.queue_free()

var _tight := false

func _show_tight() -> void:
	region_rect = Rect2(Vector2.ZERO, texture.get_size())
	modulate.a = 1.0

func _ready() -> void:
	texture = TEXTURE
	centered = false
	offset = -FEET
	# He y-sorts his children: a hair lower than his sprite, so in front of it.
	position = Vector2(0, 0.5)
	region_enabled = true
	region_rect = Rect2(Vector2.ZERO, texture.get_size())
	modulate.a = 0.0
	if _tight:
		_show_tight()

# The turns appear one after another, the ankles last, over seconds.
func tighten(seconds := 1.6) -> void:
	var size := texture.get_size()
	modulate.a = 1.0
	# Grows from the chest down: the region's height opens up, the top kept.
	region_rect = Rect2(Vector2.ZERO, Vector2(size.x, 0))
	var tween := create_tween()
	tween.tween_property(self, "region_rect", Rect2(Vector2.ZERO, size), seconds).set_trans(Tween.TRANS_LINEAR)
	await tween.finished

func loosen(seconds := 0.8) -> void:
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, seconds)
	await tween.finished
	queue_free()
