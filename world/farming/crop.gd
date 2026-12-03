extends Resource

class_name Crop

# A kind of plant that grows in a FarmTile: wheat, onions, melons. One
# picture per growth stage, from just sown (stage 0) to ready to pick, the
# ground once it is picked, and the food it gives, lying on that ground until
# someone takes it. Each is res://world/farming/crops/<id>.tres, written by
# tools/build_crops.py from world/tilesets/crops.png (the plant) and
# world/tilesets/fruits-veggies-box.png (the food). A chapter can then say
# getFarmPlot().plant(Vector2i(2, 3), "onion", 2).
#
# Growing over time, watering and harvest belong to the chapters for now. A
# tile only shows the stage it is told.

## What chapters call it, such as &"onion". Also the file name.
@export var id: StringName
## One picture per stage, first to last.
@export var stages: Array[Texture2D] = []
## The plant once harvested: an empty hole, stubble, a bare vine.
@export var harvested: Texture2D
## What the harvest leaves lying on the square: a pile, or one big fruit
## (a watermelon).
@export var produce: Texture2D
## Where the bottom middle of each plant picture stands, from the middle of
## its tile. crops.png frames are 32x64 with their bottom on the tile's
## bottom edge, so (0, 16). Plants are y-sorted from that point, so Nephi
## walks behind the tall ones.
@export var base := Vector2(0, 16)
## The same for the produce picture (32x32 from fruits-veggies-box.png).
@export var produce_base := Vector2(0, 14)

const FOLDER := "res://world/farming/crops/"

static func find(crop_id: StringName) -> Crop:
	var path := FOLDER + String(crop_id) + ".tres"
	if not ResourceLoader.exists(path):
		push_error("No crop '%s' (%s)" % [crop_id, path])
		return null
	return load(path) as Crop

func last_stage() -> int:
	return maxi(0, stages.size() - 1)

func picture(stage: int) -> Texture2D:
	if stages.is_empty():
		return null
	return stages[clampi(stage, 0, last_stage())]

const SEED_ITEM := preload("res://world/items/SeedInventoryItem.tres")

# Its seeds as a backpack item, named for the crop ("Wheat seeds"), which
# stacks and sows this crop (InventoryItem.crop_id). Put it on the pickup
# list under seed_name() before adding it.
func seeds() -> InventoryItem:
	var item := SEED_ITEM.duplicate() as InventoryItem
	item.name = seed_name()
	item.crop_id = id
	item.quantity = 1
	return item

func seed_name() -> String:
	return "%s seeds" % String(id).capitalize()
