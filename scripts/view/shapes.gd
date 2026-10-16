class_name MeadowShapes
extends RefCounted
## Deliberately cheap, flat-shaded primitives. Replace inside Visual, not rules.
static func material(color: Color, glow: bool = false) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 1.0
	if glow:
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return mat

static func mesh(parent: Node3D, shape: Mesh, color: Color, at: Vector3 = Vector3.ZERO, glow: bool = false) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = shape
	node.material_override = material(color, glow)
	node.position = at
	parent.add_child(node)
	return node

static func box(parent: Node3D, dimensions: Vector3, color: Color, at: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var shape := BoxMesh.new()
	shape.size = dimensions
	return mesh(parent, shape, color, at)

static func orb(parent: Node3D, radius: float, color: Color, at: Vector3 = Vector3.ZERO, glow: bool = false) -> MeshInstance3D:
	var shape := SphereMesh.new()
	shape.radius = radius
	shape.height = radius * 2
	shape.radial_segments = 8
	shape.rings = 4
	return mesh(parent, shape, color, at, glow)

static func cone(parent: Node3D, bottom: float, top: float, height: float, color: Color, at: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var shape := CylinderMesh.new()
	shape.bottom_radius = bottom
	shape.top_radius = top
	shape.height = height
	shape.radial_segments = 8
	return mesh(parent, shape, color, at)
