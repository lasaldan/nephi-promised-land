@tool
class_name ShipStairs
extends Area2D

# The stairs between the ship's two decks. Nephi is on whichever deck the
# side of threshold_x he stands on says, while he is on the stairs: east of
# it is the upper deck, west of it the lower. That is read from where he is,
# not from which way he crossed, so stopping on the line, turning back, or a
# cutscene walking him down cannot leave the wrong deck showing.
#
# Each deck collides on its own physics layer (named in Project Settings,
# Layer Names > 2D Physics). The ship TileSet's physics layer 0 is the upper
# deck and physics layer 1 the lower. The player only collides with the deck
# he is on (player.gd set_deck), so NPCs on the other deck keep theirs.
# Props and people need no marking: put them under Upper or Lower and, when
# the game runs, every body there moves off the "world" layer onto its
# deck's layer (_put_on_deck). The inspector still shows the layer they had.
#
# The upper rails close the stairwell on the north, south and west, open to
# the east. Lower-deck walls should close it on the north, south and east,
# open to the west, so he can only come onto the stairs from the end that
# belongs to the deck he is on.
#
# The decks are kept apart by z_index, not y-sort: nested y-sorted nodes all
# sort together by Y, so a hold tile low on screen would draw over the upper
# deck. Lower sits at z -1, Upper at 0, and player.gd set_deck gives him the z
# of his deck so he still y-sorts with its tiles. Anyone else standing below
# decks needs z -1 too. _show_deck sets his z: going up it rises at once, so
# the upper deck fading in is never drawn over him, but going down it drops
# only once the upper deck has faded out. Dropped any sooner, the half-faded
# stairs and rails would draw over him and he would look see-through.
# Off the ship (or with it hidden) he is at z 0, as on the upper deck.
#
# The Upper node fades out while he is below and back in when he comes up.
# The Lower node is hidden while he is above (nothing shows down through the
# deck), shown as soon as he starts down, and hidden once the upper deck has
# faded back in.
# Below, everything outside the ship fades away to black too (the sea, the
# land it lies off, whoever has gone ashore, the birds: see _outside()), so all
# that shows is the hold he is in, as if he can't see out of the hull, and the weather (world/weather/rain.gd, fog.gd)
# shelters over the same fade: no rain or fog drawn, the rain heard quieter.
# The DayNight dims to its indoor_color over that fade too, so the hold is
# gloomy and its oil lamps (world/props/oil_lamp.tscn) light it. While the ship
# is hidden (another chapter) nothing is sheltered or darkened, whatever deck
# he was last on.
# Put this under the Ship, so it rocks with it.

enum Deck { UPPER, LOWER }

## The light layer the hold's lamps shine on (Layer Names > 2D Render,
## "below_decks"). Everything under lower, and the player, is put on it as
## well as the default layer, so the lamps light the hold and him but never
## the upper deck fading out over them.
const BELOW_DECKS_LIGHT := 1 << 1

## Physics layers (Layer Names > 2D Physics): world, upper_deck, lower_deck.
const WORLD_LAYER := 1
const DECK_UPPER_LAYER := 2
const DECK_LOWER_LAYER := 4

## Where on the stairs the decks change over, in this node's coordinates (the
## Ship's, when it sits at the Ship's origin). West of it is below decks.
@export var threshold_x := 208.0
## The upper deck's art, which fades while he is below.
@export var upper: CanvasItem
## The lower deck's art, hidden while he is above.
@export var lower: CanvasItem
## Anything more to go black while he is below. Everything else outside the
## ship is found on its own (_outside()).
@export var outside: Array[CanvasItem] = []
## How long the upper deck takes to fade out or in.
@export var fade_seconds := 0.25
## Draws the trigger box and the threshold over the ship, in the editor and
## while playing, and tints the box with the deck he is on. Debug builds only.
@export var debug_draw := false:
	set(value):
		debug_draw = value
		queue_redraw()

var _player: Node2D
var _fade: Tween
# Everything outside put in the dark, and the modulate each had, to give back
# when he comes up. Kept until he is all the way up, so turning back halfway
# never takes a half-faded color for the real one.
var _lit: Dictionary = {}

# Where things outside go while he is below: black and see-through, so the
# black behind everything (the clear color) shows. Land drawn above the hold
# (people, plants, at z 0) then can't cover it, not even as a dark shape.
const IN_THE_DARK := Color(0, 0, 0, 0)

func _ready() -> void:
	# Above the decks, so the debug drawing is not hidden under them.
	z_index = 100
	if Engine.is_editor_hint():
		return
	_player = get_tree().get_first_node_in_group("player") as Node2D
	if _player == null:
		push_warning("ShipStairs: no player")
		return
	_player.deck_changed.connect(_show_deck)
	# Anyone brought into the hold later (a chapter's NPCs) gets the layer too.
	_add_below_light(_player)
	if lower:
		_add_below_light(lower)
	for deck in [upper, lower]:
		if deck:
			_put_on_deck(deck, _deck_layer(deck))
	get_tree().node_added.connect(_on_node_added)
	# Hiding the ship's chapter hides this too, and must not leave the world
	# sheltered.
	visibility_changed.connect(func() -> void: _show_deck(_player.deck, false))
	_show_deck(_player.deck, false)

func _exit_tree() -> void:
	if Engine.is_editor_hint():
		return
	if _fade:
		_fade.kill()
	for weather in _weather():
		weather.shelter = 0.0
	for sky in _sky():
		sky.indoors = 0.0
	for item in _lit:
		if is_instance_valid(item):
			item.modulate = _lit[item]
	_lit.clear()
	_set_player_z(false)

func _physics_process(_delta: float) -> void:
	if debug_draw:
		queue_redraw()
	if Engine.is_editor_hint():
		return
	if _player == null or not overlaps_body(_player):
		return
	var below := to_local(_player.global_position).x < threshold_x
	_player.set_deck(Deck.LOWER if below else Deck.UPPER)

func _show_deck(deck: Deck, animate: bool = true) -> void:
	var below := deck == Deck.LOWER and is_visible_in_tree()
	if _fade:
		_fade.kill()
	var shown := not below
	var outside_to := _outside_targets(below)
	if lower and below:
		lower.visible = true
	if not below:
		_set_player_z(false)
	if not animate:
		_set_player_z(below)
		if lower:
			lower.visible = below
		if upper:
			upper.modulate.a = 1.0 if shown else 0.0
			upper.visible = shown
		for item: CanvasItem in outside_to:
			item.modulate = outside_to[item]
		if not below:
			_lit.clear()
		for weather in _weather():
			weather.shelter = 1.0 if below else 0.0
		for sky in _sky():
			sky.indoors = 1.0 if below else 0.0
		return
	_fade = create_tween().set_parallel()
	if upper:
		upper.visible = true
		_fade.tween_property(upper, "modulate:a", 1.0 if shown else 0.0, fade_seconds)
	for item: CanvasItem in outside_to:
		_fade.tween_property(item, "modulate", outside_to[item], fade_seconds)
	for weather in _weather():
		_fade.tween_property(weather, "shelter", 1.0 if below else 0.0, fade_seconds)
	for sky in _sky():
		_fade.tween_property(sky, "indoors", 1.0 if below else 0.0, fade_seconds)
	if below:
		_fade.chain().tween_callback(_set_player_z.bind(true))
	if upper and not shown:
		_fade.chain().tween_callback(upper.hide)
	if lower and shown:
		_fade.chain().tween_callback(lower.hide)
	if not below:
		_fade.chain().tween_callback(func() -> void: _lit.clear())

# The modulate each thing outside goes to: into the dark going below
# (remembering how it was, unless it is dark already), and back to how it was
# coming up.
func _outside_targets(below: bool) -> Dictionary:
	var targets := {}
	if below:
		for item in _outside():
			if not _lit.has(item):
				_lit[item] = item.modulate
			targets[item] = IN_THE_DARK
	else:
		for item in _lit:
			if is_instance_valid(item):
				targets[item] = _lit[item]
	return targets

# Everything in the world but the ship and him. Going up from the ship to the
# world's root, every 2D node beside the way up: at sea the sea; moored, the
# land's set, whoever went ashore (ShipChapter.to_world), the wildlife. The UI
# is on its own CanvasLayers, so never here, and the DayNight is left alone.
func _outside() -> Array[CanvasItem]:
	var found: Array[CanvasItem] = []
	for item in outside:
		if is_instance_valid(item):
			found.append(item)
	var ship: Node = self
	while ship and not ship is ShipSway:
		ship = ship.get_parent()
	if ship == null:
		ship = get_parent()
	var way_up: Node = ship
	while way_up.get_parent() is CanvasItem:
		for beside in way_up.get_parent().get_children():
			if beside == way_up or not beside is Node2D or beside is CanvasModulate:
				continue
			if _player and (beside == _player or beside.is_ancestor_of(_player)):
				continue
			if beside not in found:
				found.append(beside)
		way_up = way_up.get_parent()
	return found

# The hold draws at z -1 under the upper deck (world.tscn), and he y-sorts
# only with what shares his z, so below decks he goes down with it.
func _set_player_z(below: bool) -> void:
	if is_instance_valid(_player):
		_player.z_index = -1 if below else 0

# The world's rain and fog, which shelter while he is below.
func _weather() -> Array[Node]:
	var found: Array[Node] = []
	for group in [Rain.GROUP, Fog.GROUP]:
		found.append_array(get_tree().get_nodes_in_group(group))
	return found

func _on_node_added(node: Node) -> void:
	if lower and lower.is_ancestor_of(node):
		_add_below_light(node)
	for deck in [upper, lower]:
		if deck and deck.is_ancestor_of(node):
			_put_on_deck(node, _deck_layer(deck))

# The physics layer of a deck: the tiles' layers (player.gd DECK_MASKS).
func _deck_layer(deck: CanvasItem) -> int:
	return DECK_UPPER_LAYER if deck == upper else DECK_LOWER_LAYER

# Every body under a deck (a fruit box, a sleeper, a goat) belongs to that
# deck alone, so nothing has to be marked by hand: whatever was on the
# "world" layer, which the player hits on both decks, moves to the deck's
# layer, and whatever collided with the world collides with the deck's
# walls too. Areas (triggers, pickups) are left as they are.
func _put_on_deck(node: Node, deck_layer: int) -> void:
	var body := node as PhysicsBody2D
	if body:
		if body.collision_layer & WORLD_LAYER:
			body.collision_layer = (body.collision_layer & ~WORLD_LAYER) | deck_layer
		if body.collision_mask & WORLD_LAYER:
			body.collision_mask |= deck_layer
	for child in node.get_children():
		_put_on_deck(child, deck_layer)

func _add_below_light(node: Node) -> void:
	var item := node as CanvasItem
	if item:
		item.light_mask |= BELOW_DECKS_LIGHT
	for child in node.get_children():
		_add_below_light(child)

# The world's DayNight, which dims while he is below.
func _sky() -> Array[Node]:
	return get_tree().get_nodes_in_group(DayNight.GROUP)

func _draw() -> void:
	if not debug_draw or not OS.is_debug_build():
		return
	var on_stairs := not Engine.is_editor_hint() and _player != null and overlaps_body(_player)
	var tint := Color(1, 0.8, 0, 0.25)
	if on_stairs:
		tint = Color(0.2, 0.6, 1, 0.35) if _player.deck == Deck.LOWER else Color(0.2, 1, 0.3, 0.35)
	for child in get_children():
		var shape_node := child as CollisionShape2D
		if shape_node == null or shape_node.shape == null:
			continue
		var rect := shape_node.shape.get_rect()
		draw_set_transform_matrix(shape_node.transform)
		draw_rect(rect, tint)
		draw_rect(rect, Color(tint, 1.0), false, 1.0)
		draw_set_transform_matrix(Transform2D.IDENTITY)
		var top := shape_node.position.y + rect.position.y * shape_node.scale.y
		var bottom := top + rect.size.y * shape_node.scale.y
		draw_line(Vector2(threshold_x, top - 8), Vector2(threshold_x, bottom + 8), Color.RED, 1.0)
	if on_stairs:
		draw_circle(to_local(_player.global_position), 2.0, Color.RED)
