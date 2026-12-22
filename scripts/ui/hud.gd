extends Control
## HUD + joystick + tombol, multitouch.

var player: CharacterBody3D
var move_finger := -1
var look_finger := -1
var stick := Vector2.ZERO
var held := {}
const STICK_RADIUS := 90.0
const BUTTONS := {"attack": Vector2(-120, -120), "jump": Vector2(-280, -90), "sprint": Vector2(-110, -280), "switch_element": Vector2(-260, -240), "toggle_camera": Vector2(-80, -420)}
const LABELS := {"attack": "attack", "jump": "jump", "sprint": "sprint", "switch_element": "elem", "toggle_camera": "cam"}

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	GameState.changed.connect(queue_redraw)
	resized.connect(queue_redraw)

func stick_center() -> Vector2:
	return Vector2(160, size.y - 160)

func button_center(action: String) -> Vector2:
	return size + BUTTONS[action]

func _draw() -> void:
	draw_circle(stick_center(), STICK_RADIUS, Color(1, 1, 1, .15))
	draw_circle(stick_center() + stick * STICK_RADIUS, 36, Color(1, 1, 1, .45))
	var font := ThemeDB.fallback_font
	for action in BUTTONS:
		var color: Color = GameState.COLORS[GameState.element] if action == "attack" else Color.BLACK
		color.a = 0.55
		draw_circle(button_center(action), 62, color)
		draw_string(font, button_center(action) + Vector2(-60, 7), GameState.t(LABELS[action]), HORIZONTAL_ALIGNMENT_CENTER, 120, 20)
	var info := "%s %d  (EXP %d/%d)   %s %d/%d   %s %d   %s" % [GameState.t("level"), GameState.level, GameState.exp_points, GameState.exp_needed(), GameState.t("hp"), GameState.hp, GameState.max_hp(), GameState.t("gold"), GameState.gold, GameState.t(GameState.element)]
	draw_string(font, Vector2(32, 42), info, HORIZONTAL_ALIGNMENT_LEFT, -1, 24)
	draw_string(font, Vector2(size.x - 100, 42), "ID / EN", HORIZONTAL_ALIGNMENT_LEFT, -1, 24)

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			_press(event.index, event.position)
		else:
			_release(event.index)
	elif event is InputEventScreenDrag:
		if event.index == move_finger:
			_move_stick(event.position)
		elif event.index == look_finger and player:
			player.look(event.relative)

func _press(finger: int, pos: Vector2) -> void:
	if pos.x > size.x - 130 and pos.y < 70:
		GameState.toggle_language()
		return
	for action in BUTTONS:
		if pos.distance_to(button_center(action)) < 70:
			held[finger] = action
			Input.action_press(action)
			return
	if pos.x < size.x * 0.4 and move_finger == -1:
		move_finger = finger
		_move_stick(pos)
	elif look_finger == -1:
		look_finger = finger

func _release(finger: int) -> void:
	if held.has(finger):
		Input.action_release(held[finger])
		held.erase(finger)
	if finger == move_finger:
		move_finger = -1
		_move_stick(stick_center())
	if finger == look_finger:
		look_finger = -1

func _move_stick(pos: Vector2) -> void:
	stick = ((pos - stick_center()) / STICK_RADIUS).limit_length(1.0)
	for pair in [["move_left", -stick.x], ["move_right", stick.x], ["move_forward", -stick.y], ["move_back", stick.y]]:
		if pair[1] > 0.0:
			Input.action_press(pair[0], pair[1])
		else:
			Input.action_release(pair[0])
	queue_redraw()
