extends RefCounted
# Original Shinobi Storm cast, mapped onto the 3D fighter styles.
# Styles 0-5 are the playable legends; 6-8 are the Ashen Hand bosses.
const ROSTER = ["SHIGURE", "HOMURA", "RAIDEN", "YUKI", "TETSU", "AKARI"]
const ALL = ["SHIGURE", "HOMURA", "RAIDEN", "YUKI", "TETSU", "AKARI", "KUROBA", "SHIRANUI", "ONIBI"]
const WEAPONS = ["KATANA", "GREAT AXE", "GREATSWORD", "FROST GREATSWORD", "GREAT AXE", "PAPER STAFF", "CROW BLADE", "TWIN BLADES", "LANTERN AXE"]
# Story chapter that must be cleared before a legend joins; -1 = boss, not selectable.
const UNLOCK = [0, 0, 1, 2, 3, 4, -1, -1, -1]
const DYES = ["6fe3ff", "ff9b3d", "b79bff", "3d8bff", "e8a85a", "f4ead8", "3a3a4a", "e05cff", "ff5a1e"]
const LIGHT = ["bfefff", "ffd23a", "e6dbff", "cfeaff", "ffe9b0", "ff8ad1", "ff3b3b", "ff6ad5", "ffd23a"]
const HAIR = ["e8f2ff", "5a1c14", "eeeeff", "9fd4ff", "14141a", "16101c", "0a0a12", "16101c", "d9d2c8"]
const ARTS = [
	"Crescent Gale",
	"Ember Cleave",
	"Thunder Step",
	"Frost Wave",
	"Quake",
	"Paper Moon",
	"Iron Crow",
	"Shadow Fang",
	"Lantern Wrath"
]
const SPEAKERS = {
	"narrator": ["", "cfd6de"],
	"shigure": ["SHIGURE", "6fe3ff"],
	"homura": ["HOMURA", "ff9b3d"],
	"raiden": ["RAIDEN", "b79bff"],
	"yuki": ["YUKI", "3d8bff"],
	"tetsu": ["TETSU", "e8a85a"],
	"akari": ["AKARI", "e05cff"],
	"kuroba": ["KUROBA", "ff3b3b"],
	"shiranui": ["SHIRANUI", "e05a6e"],
	"onibi": ["ONIBI", "ff5a1e"]
}
const GOALS = [
	"Land 3 light strikes",
	"Launch with a heavy hit",
	"Land 2 specials",
	"Win with at least 40 HP",
	"Defeat the Iron Warden"
]
const NEED = [3, 1, 2, 40, 1]
const FOES = [6, 5, 8, 2, 4]
# Six Emberfall chapters: three duels against the boss faction, then the boss.
const STORY = [
	{
		"name": "EMBERFALL BURNS", "boss": 6, "reward": 2, "stage": 0,
		"intro": [["narrator", "The Ashen Hand came at dusk. By morning Emberfall was a line of smoke."], ["shigure", "Then we fight them at dusk."], ["kuroba", "A village is only kindling. I am the spark."]],
		"outro": [["kuroba", "Impossible... a crow does not fall..."], ["shigure", "Tell your master the wind is coming."], ["narrator", "A storm monk who watched from the ridge steps out of the rain. RAIDEN joins you."]],
	},
	{
		"name": "PAPER MOON", "boss": 5, "reward": 3, "stage": 1,
		"intro": [["shiranui", "Every footstep in my grove is written on paper."], ["homura", "Then burn the paper."], ["shiranui", "Careful. Fire spreads both ways."]],
		"outro": [["shiranui", "You cut my threads... the others will not be so gentle."], ["narrator", "Out of the snowfields walks a swordsman who rarely speaks. YUKI joins you."]],
	},
	{
		"name": "STORMKEEP", "boss": 8, "reward": 4, "stage": 2,
		"intro": [["onibi", "The lantern is hungry. Bring me your storm, little sparks."], ["raiden", "It is not mine to give."], ["onibi", "Then I will take it from your bones."]],
		"outro": [["onibi", "The flame... goes out..."], ["narrator", "The keep's gates grind open. An old giant shoulders his axe. TETSU joins you."]],
	},
	{
		"name": "THE HOLLOW CROWN", "boss": 6, "reward": 7, "stage": 0,
		"intro": [["kuroba", "A crow that falls learns to fly higher."], ["tetsu", "Then I will knock you down again."], ["kuroba", "You are not the one I came for, iron man."]],
		"outro": [["kuroba", "The master... is waiting... at the lantern throne..."], ["narrator", "A shadow slips out of the smoke. AKARI joins you."]],
	},
	{
		"name": "ASH AND SILK", "boss": 5, "reward": -1, "stage": 1,
		"intro": [["shiranui", "I am the last wall before the throne."], ["akari", "Walls are for people who cannot go around."], ["shiranui", "Then try."]],
		"outro": [["shiranui", "Go... before the paper burns with me..."], ["narrator", "One gate remains."]],
	},
	{
		"name": "THE LANTERN THRONE", "boss": 8, "reward": -1, "stage": 2,
		"intro": [["onibi", "I was burning before your clan had a name."], ["shigure", "Then it is time to put you out."], ["onibi", "COME, STORM. LET US END THIS."]],
		"outro": [["onibi", "At last... the night... is quiet..."], ["shigure", "It is over. Emberfall can breathe again."], ["narrator", "The storm passes. The legends remain."]],
	},
]


static func axe(i):
	return i in [1, 4, 8]


static func heavy(i):
	return axe(i)


static func unlocked(i, story_cleared):
	return UNLOCK[i] >= 0 and story_cleared >= UNLOCK[i]
