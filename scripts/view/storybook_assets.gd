class_name StorybookAssets
extends RefCounted
## Illustrated cards in world space. The original perspective camera supplies
## parallax; depth testing supplies occlusion. Never use fixed_size or overlays.
const ATLAS = preload("res://assets/sprites/storybook/atlas-keyed-v1.png")
const OAK = preload("res://assets/sprites/storybook/oak-keyed-v1.png")
const TOOLS = preload("res://assets/sprites/ui/forest-tools-keyed-v1.png")
const TOOL_REGIONS := {
	"bottle": Rect2i(116, 235, 275, 501),
	"rune": Rect2i(540, 245, 407, 502),
	"map": Rect2i(1028, 311, 473, 418),
}
## The lower illustrated roots are draped over the actual ground plane.
const OAK_ROOT_START := 1080
const SHADER = preload("res://assets/shaders/storybook_sprite.gdshader")
const REGIONS := {
	"tree": Rect2i(5, 4, 543, 453),
	"rock": Rect2i(550, 112, 410, 340),
	"bush": Rect2i(967, 24, 429, 431),
	"leaf": Rect2i(1412, 62, 351, 362),
	"witch": Rect2i(34, 458, 456, 411),
	"staff": Rect2i(663, 459, 176, 416),
	"berries": Rect2i(1014, 502, 316, 344),
	"wisp": Rect2i(1456, 466, 240, 349),
}
static var textures: Dictionary = {}
static var materials: Dictionary = {}
static var leaf_mesh: PlaneMesh

static func texture(asset: String) -> Texture2D:
	if not textures.has(asset):
		if asset in ["oak_roots", "oak_trunk"]:
			# Reuse the decoded RGBA pixels. This is a lossless atlas split, not a
			# second matte pass (which would erode fine twigs/painted highlights).
			var oak := texture("oak").get_image()
			var region := Rect2i(0, OAK_ROOT_START, oak.get_width(), oak.get_height() - OAK_ROOT_START) if asset == "oak_roots" else Rect2i(0, 0, oak.get_width(), OAK_ROOT_START)
			var part := oak.get_region(region)
			part.generate_mipmaps()
			textures[asset] = ImageTexture.create_from_image(part)
			return textures[asset]
		# Decode the keyed source once, BEFORE generating mipmaps. Keying a mipmap
		# in the material mixes magenta into tiny leaves and creates colored fringes.
		var pixels: Image
		if TOOL_REGIONS.has(asset):
			pixels = TOOLS.get_image().get_region(TOOL_REGIONS[asset])
		else:
			pixels = OAK.get_image() if asset == "oak" else ATLAS.get_image().get_region(REGIONS[asset])
		pixels.convert(Image.FORMAT_RGBA8)
		for y in pixels.get_height():
			for x in pixels.get_width():
				var ink := pixels.get_pixel(x, y)
				var excess := minf(ink.r, ink.b) - ink.g
				var backing := smoothstep(0.28, 0.72, excess) if asset == "berries" else smoothstep(0.10, 0.55, excess)
				ink.a = 1.0 - backing
				if ink.a > 0.01:
					ink.r = clampf((ink.r - backing) / ink.a, 0.0, 1.0)
					ink.g = clampf(ink.g / ink.a, 0.0, 1.0)
					ink.b = clampf((ink.b - backing) / ink.a, 0.0, 1.0)
					if asset not in ["berries", "witch"] and excess > 0.03:
						ink.b = minf(ink.b, ink.g + 0.03)
				pixels.set_pixel(x, y, ink)
		pixels.fix_alpha_edges()
		pixels.generate_mipmaps()
		textures[asset] = ImageTexture.create_from_image(pixels)
	return textures[asset]

static func material(asset: String) -> ShaderMaterial:
	if not materials.has(asset):
		var paint := ShaderMaterial.new()
		paint.shader = SHADER
		paint.set_shader_parameter("art", texture(asset))
		paint.set_shader_parameter("wind_strength", 0.055 if asset == "bush" else (0.075 if asset in ["oak", "oak_trunk"] else 0.0))
		materials[asset] = paint
	return materials[asset]

static func sprite(asset: String, width: float, grounded: bool = true, pitch: float = 60.0) -> Sprite3D:
	var card := Sprite3D.new()
	card.name = asset.to_pascal_case() + "Sprite"
	card.texture = texture(asset)
	card.pixel_size = width / card.texture.get_width()
	card.material_override = material(asset)
	card.rotation_degrees.x = -pitch
	card.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if grounded:
		card.offset.y = card.texture.get_height() * 0.5
	return card

static func leaves(transforms: Array[Transform3D], colors: Array[Color]) -> MultiMeshInstance3D:
	if not leaf_mesh:
		leaf_mesh = PlaneMesh.new()
		leaf_mesh.size = Vector2(1.0, 1.03)
		leaf_mesh.material = material("leaf")
	var batch := MultiMeshInstance3D.new()
	batch.name = "SharedPaintedLeaves"
	batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_colors = true
	multi.mesh = leaf_mesh
	multi.instance_count = transforms.size()
	for i in transforms.size():
		multi.set_instance_transform(i, transforms[i])
		multi.set_instance_color(i, colors[i])
	batch.multimesh = multi
	return batch

static func shadow(parent: Node3D, width: float, depth: float, at: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var shade := MeshInstance3D.new()
	shade.name = "PaintedContactShadow"
	var plane := PlaneMesh.new()
	plane.size = Vector2(width, depth)
	shade.mesh = plane
	var ink := ShaderMaterial.new()
	ink.shader = preload("res://assets/shaders/storybook_shadow.gdshader")
	shade.material_override = ink
	shade.position = at + Vector3(0, 0.012, 0)
	shade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(shade)
	return shade
