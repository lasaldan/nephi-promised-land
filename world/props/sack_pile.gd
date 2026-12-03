class_name SackPile
extends Node2D

# A heap of sacks of supplies (the sack at (5,26) on
# world/tilesets/containers.png), for unloading the ship: one to take sacks
# from (gives), on the deck, and one to bring them to (takes), at the camp.
# Nephi takes or leaves one with the use button; a sack in his hands is the
# HeldTool "sack" (world/farming/tools/sack.tres), drawn on his back. Helpers
# (the Carry habit) call take_one() and add_one() themselves.
#
# The node is the front middle of the heap, where it meets the ground: the
# heap y-sorts there. It shows count sacks, at most SLOTS.size(). Made by a
# chapter, not placed in a scene:
#   var pile := SackPile.make(4, SackPile.GIVES)
#   upper().add_child(pile)
#   pile.position = Vector2(256, 112)
#   await pile.taken

signal taken
signal received

enum { GIVES, TAKES }

const SACK := preload("res://world/farming/tools/sack.tres")
const CONTAINERS := preload("res://world/tilesets/containers.png")
const SACK_REGION := Rect2(160, 832, 32, 32)

# Where each sack sits (its bottom middle, from the node), in drawing order:
# the back row, the front row, then two on top. FILL_ORDER is the order they
# fill in, front row first, so a small heap stands at the front.
const SLOTS: Array[Vector2] = [
	Vector2(-18, -9), Vector2(0, -10), Vector2(18, -9),
	Vector2(-27, 0), Vector2(-9, 1), Vector2(9, 0), Vector2(27, 1),
	Vector2(-9, -18), Vector2(9, -17),
]
const FILL_ORDER: Array[int] = [4, 5, 3, 6, 1, 0, 2, 7, 8]

## Sacks in the heap. Past SLOTS.size(), the heap just looks full.
@export var count := 0:
	set(value):
		count = maxi(0, value)
		if is_node_ready():
			_refresh()
## GIVES: Nephi takes a sack from it. TAKES: he leaves his here.
@export var kind := GIVES
## Never runs out: taking one leaves the heap as it was.
@export var endless := false
## From interact_point to Nephi's feet, in pixels.
@export var reach := 30.0
## Off: not offered to the use button.
@export var available := true

var _sprites: Array[Sprite2D] = []

static func make(sacks: int, pile_kind: int, never_runs_out := false) -> SackPile:
	var pile := SackPile.new()
	pile.count = sacks
	pile.kind = pile_kind
	pile.endless = never_runs_out
	return pile

func _ready() -> void:
	add_to_group(Interaction.GROUP)
	var region := AtlasTexture.new()
	region.atlas = CONTAINERS
	region.region = SACK_REGION
	for slot in SLOTS:
		var sprite := Sprite2D.new()
		sprite.texture = region
		sprite.centered = false
		sprite.position = slot
		sprite.offset = Vector2(-16, -31)
		add_child(sprite)
		_sprites.append(sprite)
	_refresh()

func _refresh() -> void:
	for i in _sprites.size():
		_sprites[i].visible = false
	for i in mini(count, FILL_ORDER.size()):
		_sprites[FILL_ORDER[i]].visible = true

# A helper takes a sack, if there is one.
func take_one() -> bool:
	if count <= 0:
		return false
	if not endless:
		count -= 1
	return true

func add_one() -> void:
	count += 1

# Where a helper stands to take or leave a sack: in front of the heap, a
# little to one side or the other, in world pixels.
func spot_for_helper() -> Vector2:
	return global_position + Vector2(randf_range(-26.0, 26.0), randf_range(12.0, 20.0))

# --- Interaction (core/interaction.gd) ---

func interact_kind() -> String:
	return "pickup"

func interact_point() -> Vector2:
	return global_position + Vector2(0, 8)

func interact_reach() -> float:
	return reach

func can_interact() -> bool:
	if not available or not is_visible_in_tree():
		return false
	var player := get_tree().get_first_node_in_group("player")
	if player == null:
		return false
	if kind == GIVES:
		return player.held_tool == null and count > 0
	return player.held_tool == SACK

func interact(player: Node) -> void:
	if kind == GIVES:
		if player.held_tool == null and take_one() and player.hold_tool(SACK):
			taken.emit()
	elif player.held_tool == SACK:
		player.put_away_tool()
		add_one()
		received.emit()
