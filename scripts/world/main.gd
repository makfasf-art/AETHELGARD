extends Node3D

const Player := preload("res://scripts/player/player.gd")
const Slime := preload("res://scripts/enemy/slime.gd")
const Hud := preload("res://scripts/ui/hud.gd")

var player: CharacterBody3D

func _ready() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, -30, 0)
	add_child(sun)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(.55, .75, .95)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(.6, .6, .7)
	var world := WorldEnvironment.new()
	world.environment = env
	add_child(world)

	_solid(Vector3(40, 4, 40), Vector3(0, -2, 0), Color(.3, .65, .3))  # pulau
	_solid(Vector3(120, 1, 120), Vector3(0, -5, 0), Color(.75, .65, .45))  # dasar laut
	for side in [-60.0, 60.0]:  # batas dunia tak terlihat
		_solid(Vector3(1, 30, 120), Vector3(side, 5, 0), Color.TRANSPARENT)
		_solid(Vector3(120, 30, 1), Vector3(0, 5, side), Color.TRANSPARENT)
	var sea := PlaneMesh.new()
	sea.size = Vector2(120, 120)
	Build.mesh(self, sea, Color(.1, .4, .8, .6), Vector3(0, -0.5, 0))

	player = Player.new()
	add_child(player)
	var elements := ["fire", "water", "earth"]
	var spots := [Vector3(12, .2, 0), Vector3(-12, .2, 6), Vector3(0, .2, -14), Vector3(10, .2, 12), Vector3(-10, .2, -10)]
	for i in spots.size():
		spawn_slime(spots[i], elements[i % 3])

	var layer := CanvasLayer.new()
	add_child(layer)
	var hud := Hud.new()
	hud.player = player
	layer.add_child(hud)

func _solid(size: Vector3, pos: Vector3, color: Color) -> void:
	var body := StaticBody3D.new()
	body.position = pos
	add_child(body)
	var shape := BoxShape3D.new()
	shape.size = size
	Build.collider(body, shape)
	if color.a > 0.0:
		var box := BoxMesh.new()
		box.size = size
		Build.mesh(body, box, color)

func spawn_slime(pos: Vector3, element: String) -> void:
	var slime := Slime.new()
	slime.position = pos
	slime.element = element
	slime.died.connect(_on_slime_died)
	add_child(slime)

func _on_slime_died(slime: Node) -> void:
	var pos: Vector3 = slime.home
	var element: String = slime.element
	get_tree().create_timer(8.0, false).timeout.connect(spawn_slime.bind(pos, element))
