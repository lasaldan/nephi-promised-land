extends ShipChapter

# The storm is over, on the ShipAtSea Set: a calm, bright day, the ship back
# on its course, the deck still strewn with what the storm threw about (the
# StormMess under Ship/Decks/Upper) and Nephi's wrists still sore. He sets about
# putting it right, a chore at a time: three bananas back in their crate,
# three apples, three oranges, then the loose ropes coiled at the foot of the
# mast. Each is offered on its own, and prayer for guidance points to the
# nearest still lying about. After each chore someone who has stayed below
# through the storm comes up and stands at the rail looking out, feeling safe
# to move about again. Meanwhile the sun dries the puddles and his wrists
# heal.
#
# Then "Many days later...", 1 Nephi 18:23 on black, and it ends there: the
# arrival in the promised land fades in from it (land_arrival).

const NOON := 11.0

const HELMSMAN := "ishmael_son_1"
const HELM_SPOT := Vector2(520, 96)
const NEPHI_START := Vector2(530, 134)

# Seconds the sun takes to dry the puddles, and his wrists to heal.
const DRY_SECONDS := 150.0
const HEAL_SECONDS := 120.0

# How many of each the pack takes, and how near (tiles) the spot he puts
# them at he must come.
const PER_ROUND := 3
const PUT_REACH := 0.75
const SET_DOWN_SECONDS := 0.8

# The rounds in order. item is what StormMess offers and the pack takes;
# bin the crate it goes back into (Ship/Decks/Upper, its front edge where he puts
# it, in the Ship's pixels), or "" for the ropes, which go to the coil at the
# mast's foot. Then who comes up from the hold, and where they stand at the
# rail and which way they look out.
const CHORES := [
	{"item": "Banana", "bin": "BananaBox", "front": Vector2(48, 110),
		"left": "quest_bananas_left", "put": "quest_bananas_to_crate",
		"up": {"sam": [Vector2(200, 66), "up"]}},
	{"item": "Apple", "bin": "FruitBox3", "front": Vector2(80, 172),
		"left": "quest_apples_left", "put": "quest_apples_to_crate",
		"up": {"sister_1": [Vector2(-16, 106), "left"]}},
	{"item": "Orange", "bin": "FruitBox4", "front": Vector2(49, 172),
		"left": "quest_oranges_left", "put": "quest_oranges_to_crate",
		"up": {"jacob": [Vector2(124, 198), "down"], "joseph": [Vector2(146, 198), "down"]}},
	{"item": "Rope", "bin": "", "front": Vector2(298, 172),
		"left": "quest_ropes_left", "put": "quest_ropes_to_mast",
		"up": {"zoram": [Vector2(392, 198), "down"]}},
]
# Seconds between two people setting off up the stairs together.
const UP_GAP_SECONDS := 1.2

# Below: the storm over, but Sariah and Lehi still sick abed, the babies
# being settled, Laman and Lemuel sitting apart by the bow crates.
func everyone() -> Dictionary:
	var plan := storm_hold()
	plan[HELMSMAN] = {"deck": UPPER, "at": HELM_SPOT, "facing": "left", "habit": Tend.new("left")}
	plan["laman"] = {"deck": LOWER, "at": Vector2(100, 150), "facing": "right", "sit": true}
	plan["lemuel"] = {"deck": LOWER, "at": Vector2(104, 176), "facing": "right", "sit": true}
	return plan

func _init() -> void:
	id = "ship_tidy"
	title = "After the Storm"
	starts_after = "ship_loosed"
	ends_on = END_ON_CUTSCENE
	set_id = "ship_at_sea"

func setup(w):
	super(w)
	disablePlayerControls()
	await setTimeOfDay(NOON, 0.0)
	set_lanterns_lit(false)
	calm_at_once()
	stage(everyone())
	place_player(UPPER, NEPHI_START, "left")
	MastBonds.untie(getPlayer())
	SoreWrists.show_on(getPlayer()).modulate.a = 1.0
	storm_mess().strew(true, true, true)
	getPlayer().empty_inventory(false)

func play():
	await endCutscene(false, true)
	disablePlayerControls()
	storm_mess().dry_puddles(DRY_SECONDS)
	SoreWrists.show_on(getPlayer()).heal(HEAL_SECONDS)
	await delay(1.0)
	await show_dialogue("tidy_food")

	for chore in CHORES:
		await _gather(chore)
		await _put_away(chore)
		_come_up(chore.up)

	await delay(4.0)
	await fade_out_and_hold()
	await showCaption("many_days_later", 2.5)
	await showScroll("1_nephi_18_23")
	await waitForScrollVoice()
	await delay(6.0)
	await hideScroll()
	# Many days on: no sign of the storm left, and his wrists long healed.
	storm_mess().clear()
	SoreWrists.clear_from(getPlayer())

# Pick up everything of the chore's item, the count going down as he does.
func _gather(chore: Dictionary) -> void:
	var mess := storm_mess()
	var item_name: String = chore.item
	mess.offer(item_name)
	setPickupList(item_name)
	setPickupLimit(PER_ROUND)
	var goal := setGuidance(func() -> Variant: return _nearest(mess.left(item_name)))
	enablePlayerControls()
	var left := mess.left(item_name).size()
	while left > 0:
		world.setQuest(chore.left, "", left)
		while mess.left(item_name).size() == left:
			await nextFrame()
		left = mess.left(item_name).size()
	clearGuidance(goal)
	mess.offer("")
	setPickupList()

# And put them back: into their crate, or the ropes coiled by the mast.
func _put_away(chore: Dictionary) -> void:
	world.setQuest(chore.put)
	await waitForPlayerAtSpot(UPPER, chore.front, PUT_REACH)
	disablePlayerControls()
	world.setQuest("")
	var player = getPlayer()
	if chore.bin != "":
		faceToward(player, upper().get_node(chore.bin))
	else:
		player.facing = "up"
	# One work cycle (player.gd), set down halfway through it.
	player.play_work(SET_DOWN_SECONDS)
	await delay(SET_DOWN_SECONDS * 0.5)
	emptyBackpack()
	if chore.bin == "":
		storm_mess().coil_ropes()
	await delay(SET_DOWN_SECONDS * 0.5)
	enablePlayerControls()

# Someone (or two) up from the hold to stand at the rail, looking out. Not
# awaited: Nephi goes on with the next chore.
func _come_up(who: Dictionary) -> void:
	for cast_name in who:
		var place: Array = who[cast_name]
		climb_up(person(cast_name), [place[0]], place[1])
		await delay(UP_GAP_SECONDS)

# Where prayer for guidance points: the nearest of these to Nephi, or nowhere.
func _nearest(pickups: Array[Collectable]) -> Variant:
	var from: Vector2 = getPlayer().global_position
	var best: Variant = null
	for pickup in pickups:
		var at := pickup.interact_point()
		if best == null or from.distance_to(at) < from.distance_to(best):
			best = at
	return best
