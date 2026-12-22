extends Node
var failed := 0

func check(ok: bool, title: String) -> void:
	print(("LULUS " if ok else "GAGAL ") + title)
	failed += 0 if ok else 1

func wait(frames: int) -> void:
	for i in frames:
		await get_tree().physics_frame

func _ready() -> void:
	GameState.save_path = "user://test_save.json"  # jangan timpa save asli
	GameState.level = 1; GameState.exp_points = 0; GameState.gold = 0; GameState.hp = 100; GameState.element = "fire"
	var main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	var p = main.player
	await wait(60)
	check(p.is_on_floor(), "pemain berdiri di pulau")
	var z: float = p.position.z
	Input.action_press("move_forward"); await wait(30); Input.action_release("move_forward")
	check(p.position.z < z - 1.0, "bergerak maju")
	Input.action_press("jump"); await wait(10); Input.action_release("jump")
	check(p.position.y > 0.5, "lompat")
	await wait(60)
	p.toggle_camera(); check(p.arm.spring_length == 0.0, "kamera first person"); p.toggle_camera()
	var slime = main.get_children().filter(func(n): return n.is_in_group("enemy"))[0]
	p.position = slime.position + Vector3(0, 0, 5)
	Input.action_press("attack"); await wait(150); Input.action_release("attack")
	check(GameState.gold >= 5 and GameState.exp_points + GameState.level > 1, "serangan membunuh slime, dapat hadiah")
	p.position = Vector3(26, 1, 0); await wait(120)
	check(p.swimming and p.position.y > -2.5, "berenang mengapung")
	p.yaw.rotation.y = PI / 2  # hadap ke pulau (-X)
	Input.action_press("move_forward"); Input.action_press("jump"); await wait(150)
	Input.action_release("move_forward"); Input.action_release("jump"); await wait(60)
	check(p.position.x < 20.0 and p.position.y > -0.1, "naik dari laut ke pulau")
	var gold := GameState.gold
	GameState.save_game(); GameState.gold = 999; GameState.load_game()
	check(GameState.gold == gold, "save/load")
	p.hurt(999); check(GameState.hp == GameState.max_hp() and p.position == p.spawn, "respawn")
	var hud = main.find_children("*", "Control", true, false)[0]
	hud._press(0, hud.stick_center() + Vector2(0, -90)); hud._press(1, hud.button_center("jump"))
	check(Input.is_action_pressed("move_forward") and Input.is_action_pressed("jump"), "multitouch tekan")
	hud._release(0); hud._release(1)
	check(not Input.is_action_pressed("move_forward") and not Input.is_action_pressed("jump"), "multitouch lepas")
	DirAccess.remove_absolute(GameState.save_path)
	print("SELESAI, gagal = %d" % failed)
	get_tree().quit(failed)
