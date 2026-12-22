class_name Build
## Pembuat mesh dan collider sederhana.

static func mesh(parent: Node3D, shape: Mesh, color: Color, pos := Vector3.ZERO) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = shape
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	if color.a < 1.0:
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	node.material_override = material
	node.position = pos
	parent.add_child(node)
	return node

static func collider(parent: Node3D, shape: Shape3D, pos := Vector3.ZERO) -> void:
	var node := CollisionShape3D.new()
	node.shape = shape
	node.position = pos
	parent.add_child(node)
