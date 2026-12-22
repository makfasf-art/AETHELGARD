extends Area3D

var element := "fire"
var direction := Vector3.FORWARD
var life := 1.5

func _ready() -> void:
	collision_layer = 0
	collision_mask = 5
	var shape := SphereShape3D.new()
	shape.radius = 0.25
	Build.collider(self, shape)
	var ball := SphereMesh.new()
	ball.radius = 0.2
	ball.height = 0.4
	Build.mesh(self, ball, GameState.COLORS[element])
	body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	position += direction * 22.0 * delta
	life -= delta
	if life <= 0.0:
		queue_free()

func _on_body_entered(target: Node3D) -> void:
	if is_queued_for_deletion():
		return
	if target.has_method("take_hit"):
		target.take_hit(20 + GameState.level * 2, element)
	queue_free()
