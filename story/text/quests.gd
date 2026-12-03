class_name Quests

# Quest words, looked up by key, so world.setQuest("quest_return_to_lehi")
# shows them and a tap on the quest plaque has the narrator read them from
# res://voice/narrator/<key>.mp3 (made by tools/voice/generate.py). Quests are
# never read aloud on their own; a child who can't read yet taps to hear one.
# A quest that counts down is in COUNTED too, and is read aloud as its key
# here, which leaves the number out:
#   world.setQuest("quest_more_ore", "", left)
# Keep each entry on one line so tools/voice/build_manifest.py can read it.
const TEXT := {
	"quest_check_on_sam": "Check on Sam at the helm",
	"quest_check_animals": "Check on the animals below deck",
	"quest_banana_for_mother": "Get Mother a banana from upstairs",
	"quest_banana_to_mother": "Take the banana to Mother",
	"quest_check_course": "Make sure the ship is on course",
	"quest_get_fire_stones": "Get the fire stones from below deck",
	"quest_return_fire_stones": "Put the fire stones back",
	"quest_gather_at_bow": "Gather with the family at the bow",
	"quest_speak_with_brothers": "Speak with Laman and Lemuel",
	"quest_check_on_family": "Check on your family below deck",
	"quest_check_on_lehi": "Check on Lehi",
	"quest_check_on_sariah": "Check on Sariah",
	"quest_check_liahona": "Check the Liahona",
	"quest_pray_at_liahona": "Hold the pray button and pray",
	"quest_steer_again": "Steer the ship the right way again",
	"quest_bananas_to_crate": "Put the bananas back in their crate",
	"quest_apples_to_crate": "Put the apples back in their crate",
	"quest_oranges_to_crate": "Put the oranges back in their crate",
	"quest_ropes_to_mast": "Coil the ropes by the mast",
	"quest_join_family_on_beach": "Join the family on the beach",
	"quest_find_camp": "Find a good camping spot",
	"quest_return_to_lehi": "Return to Lehi",
	"quest_sack_from_ship": "Help unload: take a sack from the ship",
	"quest_sack_to_camp": "Carry the sack to the fire pit",
	"quest_light_fire": "Light the fire with the fire stones",
	"quest_gather_at_fire": "Join the family at the fire",
	"quest_take_hoe": "Take the hoe by the fields",
	"quest_till_a_field": "Pick a field and start tilling it",
	"quest_till_next_field": "Start tilling another field",
	"quest_seeds_from_mother": "Get seeds from Mother",
	"quest_sow_seeds": "Sow the seeds in a tilled field",
	"quest_take_can": "Take the watering can by the hoe",
	"quest_fill_can": "Fill the watering can at the stream",
	"quest_finish_fields": "Help finish the fields",
}

# Quests that count down, by the key a tap reads (which leaves the number
# out). Each has the words for one left and for more, with %d for the count,
# so a language with other plural rules can say each its own way:
#   world.setQuest("quest_more_ore", "", left)
const COUNTED := {
	# "quest_more_seeds": ["Collect %d more seed", "Collect %d more seeds"],
	"quest_lamps_left": ["Light %d more upper lamp", "Light %d more upper lamps"],
	"quest_bananas_left": ["Pick up %d more banana", "Pick up %d more bananas"],
	"quest_apples_left": ["Pick up %d more apple", "Pick up %d more apples"],
	"quest_oranges_left": ["Pick up %d more orange", "Pick up %d more oranges"],
	"quest_ropes_left": ["Pick up %d more loose rope", "Pick up %d more loose ropes"],
	"quest_till_left": ["Till %d more square", "Till %d more squares"],
	"quest_sow_left": ["Sow %d more seed", "Sow %d more seeds"],
	"quest_water_left": ["Water %d more seed", "Water %d more seeds"],
}

# A key returns its words in the current language: the translation whose
# context is the key (translations/es.po), or the English here. Anything else
# is shown as written.
static func lookup(key_or_text: String) -> String:
	if not TEXT.has(key_or_text):
		return key_or_text
	return Language.t(TEXT[key_or_text], key_or_text)

# A COUNTED quest with count filled in: "Collect 3 more ore".
static func counted(key: String, count: int) -> String:
	var forms: Array = COUNTED.get(key, [])
	if forms.is_empty():
		push_warning("No counted quest '%s' in Quests.COUNTED" % key)
		return lookup(key)
	return Language.t_n(forms[0], forms[1], count, key) % count
