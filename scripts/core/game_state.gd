extends Node
## Data pemain, bahasa, dan save/load.
signal changed

const ELEMENTS := ["fire", "water", "earth"]
const COLORS := {"fire": Color(1, .4, .1), "water": Color(.2, .6, 1), "earth": Color(.55, .4, .2)}
const STRONG := {"fire": "earth", "earth": "water", "water": "fire"}
const TEXT := {
	"id": {"level": "Level", "hp": "Nyawa", "gold": "Emas", "fire": "Api", "water": "Air", "earth": "Tanah", "jump": "Lompat", "attack": "Serang", "sprint": "Lari", "cam": "Kamera", "elem": "Elemen"},
	"en": {"level": "Level", "hp": "HP", "gold": "Gold", "fire": "Fire", "water": "Water", "earth": "Earth", "jump": "Jump", "attack": "Attack", "sprint": "Sprint", "cam": "Camera", "elem": "Element"},
}

var save_path := "user://save.json"
var level := 1
var exp_points := 0
var gold := 0
var hp := 100
var element := "fire"
var language := "id"

func _ready() -> void:
	for pair in [["attack", KEY_J], ["toggle_camera", KEY_V], ["switch_element", KEY_Q]]:
		if not InputMap.has_action(pair[0]):
			InputMap.add_action(pair[0])
			var key := InputEventKey.new()
			key.physical_keycode = pair[1]
			InputMap.action_add_event(pair[0], key)
	load_game()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_game()

func t(key: String) -> String:
	return TEXT[language][key]

func max_hp() -> int:
	return 100 + (level - 1) * 10

func exp_needed() -> int:
	return level * 50

func add_reward(xp: int, coins: int) -> void:
	exp_points += xp
	gold += coins
	while exp_points >= exp_needed():
		exp_points -= exp_needed()
		level += 1
		hp = max_hp()
	save_game()
	changed.emit()

func damage(amount: int) -> void:
	hp = maxi(hp - amount, 0)
	changed.emit()

func next_element() -> void:
	element = ELEMENTS[(ELEMENTS.find(element) + 1) % ELEMENTS.size()]
	changed.emit()

func toggle_language() -> void:
	language = "en" if language == "id" else "id"
	save_game()
	changed.emit()

func save_game() -> void:
	var file := FileAccess.open(save_path, FileAccess.WRITE)
	if file == null:
		push_warning("Gagal menyimpan: %s" % FileAccess.get_open_error())
		return
	file.store_string(JSON.stringify({"level": level, "exp": exp_points, "gold": gold, "hp": hp, "element": element, "language": language}))

func load_game() -> void:
	if not FileAccess.file_exists(save_path):
		return
	var data = JSON.parse_string(FileAccess.get_file_as_string(save_path))
	if not data is Dictionary:
		return
	level = maxi(int(data.get("level", 1)), 1)
	exp_points = maxi(int(data.get("exp", 0)), 0)
	gold = maxi(int(data.get("gold", 0)), 0)
	hp = clampi(int(data.get("hp", max_hp())), 1, max_hp())
	if data.get("element") in ELEMENTS:
		element = data.element
	if data.get("language") in TEXT:
		language = data.language
	changed.emit()
