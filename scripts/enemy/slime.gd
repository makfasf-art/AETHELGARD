extends CharacterBody3D

signal died(slime: Node)

var element := "earth"
var hp := 50
var attack_timer := 0.0
var home := Vector3.ZERO

func _ready() -> void:
	add_to_group("enemy")
	collision_layer = 4
	collision_mask = 1
	home = position
	var shape := SphereShape3D.new()
	shape.radius = 0.6
	Build.collider(self, shape, Vector3(0, .6, 0))
	var ball := SphereMesh.new()
	ball.radius = 0.6
	ball.height = 1.0
	Build.mesh(self, ball, GameState.COLORS[element], Vector3(0, .55, 0))

func _physics_process(delta: float) -> void:
	attack_timer = maxf(attack_timer - delta, 0.0)
	var player := get_tree().get_first_node_in_group("player") as Node3D
	var goal := home
	if player:
		var gap := player.global_position - global_position
		if gap.length() < 10.0 and player.global_position.y > -0.5:
			goal = player.global_position
		if gap.length() < 1.4 and attack_timer == 0.0:
			attack_timer = 1.2
			player.hurt(8)
	var move := goal - global_position
	move.y = 0
	var walk := move.normalized() * 2.5 if move.length() > 1.0 else Vector3.ZERO
	velocity = Vector3(walk.x, velocity.y - 18.0 * delta, walk.z)
	move_and_slide()
	position.x = clampf(position.x, -19.0, 19.0)
	position.z = clampf(position.z, -19.0, 19.0)

func take_hit(amount: int, attack_element: String) -> void:
	if hp <= 0:
		return
	if GameState.STRONG[attack_element] == element:
		amount = int(amount * 1.5)
	hp -= amount
	if hp <= 0:
		GameState.add_reward(20, 5)
		died.emit(self)
		queue_free()
