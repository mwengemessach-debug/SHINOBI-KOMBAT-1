extends RefCounted
const DYES = ["f26416", "ae1537", "b9ccdf", "952668", "218f66", "c3ecff", "962b21", "3e48ac"]
const LIGHT = ["ffae31", "ff2459", "ffef8c", "fa74ff", "68ffb9", "83eaff", "ff571c", "45daff"]
const HAIR = ["221b2c", "19152a", "ebefff", "d72143", "182731", "e1efff", "33192a", "182445"]
const ARTS = [
	"Solar rush",
	"Blood tithe",
	"Thunderstep",
	"Silk snare",
	"Gale lift",
	"Frost seal",
	"Fault breaker",
	"Sky split"
]
const GOALS = [
	"Land 3 light strikes",
	"Launch with a heavy hit",
	"Land 2 specials",
	"Win with at least 40 HP",
	"Defeat the Iron Warden"
]
const NEED = [3, 1, 2, 40, 1]
const FOES = [4, 3, 5, 2, 6]


static func axe(i):
	return i in [1, 3, 6]
