extends CharacterBody3D

const WALK := 5.0
const RUN := 8.5
const GRAVITY := 18.0
const WATER_Y := -0.5
const Projectile := preload("res://scripts/combat/projectile.gd")

var spawn := Vector3(0, 0.2, 0)
var first_person := false
var swimming := false
var cooldown := 0.0
var yaw := Node3D.new()
var arm := SpringArm3D.new()
var camera := Camera3D.new()
var body: MeshInstance3D

func _ready() -> void:
	add_to_group("player")
	collision_layer = 2
	collision_mask = 5
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.4
	capsule.height = 1.7
	Build.collider(self, capsule, Vector3(0, 0.85, 0))
	var shape := CapsuleMesh.new()
	shape.radius = 0.4
	shape.height = 1.7
	body = Build.mesh(self, shape, Color(.45, .3, .75), Vector3(0, 0.85, 0))
	var face := BoxMesh.new()
	face.size = Vector3(.45, .15, .1)
	Build.mesh(body, face, Color.WHITE, Vector3(0, .45, -.38))
	add_child(yaw)
	yaw.position.y = 1.5
	yaw.add_child(arm)
	arm.collision_mask = 1
	arm.spring_length = 5.0
	arm.rotation.x = -0.3
	arm.add_child(camera)
	camera.current = true
	position = spawn

func look(delta: Vector2) -> void:
	yaw.rotate_y(-delta.x * 0.005)
	arm.rotation.x = clampf(arm.rotation.x - delta.y * 0.005, -1.2, 0.8)

func toggle_camera() -> void:
	first_person = not first_person
	arm.spring_length = 0.0 if first_person else 5.0
	body.visible = not first_person

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_RIGHT:
		look(event.relative)

func _physics_process(delta: float) -> void:
	cooldown = maxf(cooldown - delta, 0.0)
	if Input.is_action_just_pressed("toggle_camera"):
		toggle_camera()
	if Input.is_action_just_pressed("switch_element"):
		GameState.next_element()
	if Input.is_action_pressed("attack") and cooldown == 0.0:
		attack()

	swimming = position.y < WATER_Y - 0.4
	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := yaw.global_basis * Vector3(input.x, 0, input.y)
	var speed := RUN if Input.is_action_pressed("sprint") else WALK
	if swimming:
		speed *= 0.6
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed

	if swimming and velocity.y <= 4.0:
		# Mengapung; lompat di tepi untuk naik ke darat.
		velocity.y = clampf((WATER_Y - 1.0 - position.y) * 3.0, -2.0, 2.0)
		if Input.is_action_pressed("jump") and is_on_wall():
			velocity.y = 8.5
	elif is_on_floor() and Input.is_action_just_pressed("jump"):
		velocity.y = 7.0
	else:
		velocity.y -= GRAVITY * delta
	move_and_slide()

	if direction.length() > 0.1 and not first_person:
		body.rotation.y = lerp_angle(body.rotation.y, atan2(-direction.x, -direction.z), 12.0 * delta)
	elif first_person:
		body.rotation.y = yaw.rotation.y

## Bidik otomatis musuh terdekat di depan kamera (ramah layar sentuh).
func aim_direction(origin: Vector3) -> Vector3:
	var forward := -camera.global_basis.z
	var flat := Vector3(forward.x, 0, forward.z).normalized()
	var best := 14.0
	var result := forward if first_person else flat
	for enemy in get_tree().get_nodes_in_group("enemy"):
		var offset: Vector3 = enemy.global_position + Vector3(0, .5, 0) - origin
		if offset.length() < best and flat.dot(offset.normalized()) > 0.5:
			best = offset.length()
			result = offset.normalized()
	return result

func attack() -> void:
	cooldown = 0.45
	var bolt := Projectile.new()
	var origin := global_position + Vector3(0, 1.1, 0)
	bolt.element = GameState.element
	bolt.direction = aim_direction(origin)
	bolt.position = origin
	get_parent().add_child(bolt)

func hurt(amount: int) -> void:
	GameState.damage(amount)
	if GameState.hp == 0:
		GameState.hp = GameState.max_hp()
		position = spawn
		velocity = Vector3.ZERO
		GameState.changed.emit()
