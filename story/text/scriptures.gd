class_name Scriptures

# Text for ScriptureScroll, looked up by key so chapters can say
# showScroll("1_nephi_17_8") instead of pasting the verse inline.
# Values are BBCode, so [i]...[/i] and [center]...[/center] work.
const TEXT := {
	"1_nephi_18_8": "And it came to pass after we had all gone down into the ship, ... we did put forth into the sea and were driven forth before the wind towards the promised land.\n\n[right][i]1 Nephi 18:8[/i][/right]",
	"1_nephi_18_9": "And after we had been driven forth before the wind for the space of many days, behold, my brethren and the sons of Ishmael and also their wives began to make themselves merry, insomuch that they began to dance, and to sing, and to speak with much rudeness,\n\n[right][i]1 Nephi 18:9[/i][/right]",
	"1_nephi_18_9_rudeness": "yea, even that they did forget by what power they had been brought thither; yea, they were lifted up unto exceeding rudeness.\n\n[right][i]1 Nephi 18:9[/i][/right]",
	"1_nephi_18_10": "And I, Nephi, began to fear exceedingly lest the Lord should be angry with us, and smite us because of our iniquity, that we should be swallowed up in the depths of the sea;\n\n[right][i]1 Nephi 18:10[/i][/right]",
	"1_nephi_18_11": "And it came to pass that Laman and Lemuel did take me and bind me with cords, and they did treat me with much harshness;\n\n[right][i]1 Nephi 18:11[/i][/right]",
	"1_nephi_18_12": "And it came to pass that after they had bound me insomuch that I could not move, the compass, which had been prepared of the Lord, did cease to work.\n\n[right][i]1 Nephi 18:12[/i][/right]",
	"1_nephi_18_13": "Wherefore, they knew not whither they should steer the ship,\n\n[right][i]1 Nephi 18:13[/i][/right]",
	"1_nephi_18_13_storm": "insomuch that there arose a great storm, yea, a great and terrible tempest, and we were driven back upon the waters for the space of three days;\n\n[right][i]1 Nephi 18:13[/i][/right]",
	"1_nephi_18_17": "Now my father, Lehi, had said many things unto them, and also unto the sons of Ishmael; but, behold, they did breathe out much threatenings against anyone that should speak for me;\n\n[right][i]1 Nephi 18:17[/i][/right]",
	"1_nephi_18_13_frightened": "They began to be frightened exceedingly lest they should be drowned in the sea; nevertheless they did not loose me.\n\n[right][i]1 Nephi 18:13[/i][/right]",
	"1_nephi_18_15_swallowed": "And it came to pass that we were about to be swallowed up in the depths of the sea.\n\n[right][i]1 Nephi 18:15[/i][/right]",
	"1_nephi_18_15_loosed": "And after we had been driven back upon the waters for the space of four days, my brethren began to see that the judgments of God were upon them, and that they must perish save that they should repent of their iniquities; wherefore, they came unto me, and loosed the bands which were upon my wrists, ... and also mine ankles.\n\n[right][i]1 Nephi 18:15[/i][/right]",
	"1_nephi_18_16": "I did look unto my God, and I did praise him all the day long; and I did not murmur against the Lord because of mine afflictions.\n\n[right][i]1 Nephi 18:16[/i][/right]",
	"1_nephi_18_22": "And it came to pass that I, Nephi, did guide the ship, that we sailed again towards the promised land.\n\n[right][i]1 Nephi 18:22[/i][/right]",
	"1_nephi_18_23": "And it came to pass that after we had sailed for the space of many days we did arrive at the promised land;\n\n[right][i]1 Nephi 18:23[/i][/right]",
	"1_nephi_18_23_tents": "and we went forth upon the land, and did pitch our tents; and we did call it the promised land.\n\n[right][i]1 Nephi 18:23[/i][/right]",
	"1_nephi_18_24": "And it came to pass that we did begin to till the earth, and we began to plant seeds; yea, we did put all our seeds into the earth, which we had brought from the land of Jerusalem.\n\n[right][i]1 Nephi 18:24[/i][/right]",
}

# A key returns its text in the current language: the translation whose
# context is the key (translations/es.po), or the English here. Anything else
# is shown as written.
static func lookup(key_or_text: String) -> String:
	if not TEXT.has(key_or_text):
		return key_or_text
	return Language.t(TEXT[key_or_text], key_or_text)
