extends Node
## Mesh-only compound layer. The orthographic projection maps its ground back
## to the existing 2D combat coordinates; there are no collision/gameplay nodes.
const TILT := 0.96
const ORIGIN := Vector2(480, 270)
const Y_SCALE := 0.8191915683 # sin(TILT)
var target: SubViewport
var stage: Node3D
var roofs: Node3D
var fence: Node3D
var view: Camera3D
var key: DirectionalLight3D
var fill: Environment
var coverage := Rect2()
var blocks := BoxMesh.new()
var materials: Dictionary = {}

func _ready() -> void:
	target = SubViewport.new()
	target.own_world_3d = true
	target.transparent_bg = true
	target.size = Vector2i(1280, 720)
	target.msaa_3d = Viewport.MSAA_2X
	target.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	add_child(target)
	stage = Node3D.new()
	target.add_child(stage)
	blocks.size = Vector3.ONE
	view = Camera3D.new()
	view.projection = Camera3D.PROJECTION_ORTHOGONAL
	view.near = 1.0
	view.far = 2300.0
	stage.add_child(view)
	view.current = true
	fill = Environment.new()
	fill.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	fill.ambient_light_color = Color("#a6b4ce")
	fill.ambient_light_energy = 0.7
	view.environment = fill
	key = DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-51, -36, 0)
	stage.add_child(key)
	roofs = Node3D.new()
	stage.add_child(roofs)
	fence = Node3D.new()
	stage.add_child(fence)
	_house()
	_perimeter()

func plane(p: Vector2, height := 0.0) -> Vector3:
	return Vector3(p.x - ORIGIN.x, height, (p.y - ORIGIN.y) / Y_SCALE)

func sync(rect: Rect2, night: float, roof_visible: bool, integrity: float) -> void:
	coverage = rect
	if not is_instance_valid(view): return
	var width := clampi(roundi(720.0 * rect.size.x / maxf(1.0, rect.size.y)), 720, 1920)
	if target.size.x != width: target.size = Vector2i(width, 720)
	var center := plane(rect.get_center())
	view.position = center + Vector3(0, sin(TILT) * 900.0, cos(TILT) * 900.0)
	view.rotation.x = -TILT
	view.size = rect.size.y
	key.light_color = Color("#ffe3c1").lerp(Color("#92abff"), night)
	key.light_energy = lerpf(0.97, 0.44, night)
	fill.ambient_light_energy = lerpf(0.72, 0.41, night)
	roofs.visible = roof_visible
	fence.visible = integrity > 0.0

func render_on(canvas: Node2D) -> bool:
	if not is_instance_valid(target) or coverage.size.y <= 0.0: return false
	if DisplayServer.get_name() == "headless": return false
	canvas.draw_texture_rect(target.get_texture(), coverage, false)
	return true

func _material(hex: String, glow := false) -> StandardMaterial3D:
	if not materials.has(hex):
		var result := StandardMaterial3D.new()
		result.albedo_color = Color(hex)
		result.roughness = 0.88
		if glow:
			result.emission_enabled = true
			result.emission = Color(hex)
			result.emission_energy_multiplier = 0.86
		materials[hex] = result
	return materials[hex]

func _box(parent: Node3D, pos: Vector3, extents: Vector3, hex: String, angle := Vector3.ZERO, glow := false) -> void:
	var piece := MeshInstance3D.new()
	piece.mesh = blocks
	piece.material_override = _material(hex, glow)
	parent.add_child(piece)
	piece.position = pos
	piece.scale = extents
	piece.rotation = angle

func _house() -> void:
	var anchor := plane(Vector2(480, 337))
	_box(stage, anchor + Vector3(0, 3, 0), Vector3(210, 6, 109), "#47494a")
	_box(stage, anchor + Vector3(0, 8, 0), Vector3(193, 5, 95), "#9b7250")
	for i in range(12):
		_box(stage, anchor + Vector3(-87 + i * 16, 10.7, 0), Vector3(0.9, 0.55, 95), "#6d4c36")
	_box(stage, anchor + Vector3(-53, 12, -11), Vector3(52, 2.8, 45), "#c5ac75")
	_box(stage, anchor + Vector3(44, 14, 4), Vector3(39, 8, 25), "#614837")
	_box(stage, anchor + Vector3(50, 15, -31), Vector3(60, 10, 13), "#4c332b")
	_box(stage, anchor + Vector3(-36, 14, 29), Vector3(49, 9, 20), "#857058")
	_box(stage, anchor + Vector3(0, 5, 64), Vector3(85, 10, 23), "#674e43")
	_box(stage, anchor + Vector3(0, 2, 77), Vector3(91, 4, 10), "#6d6761")
	_box(roofs, anchor + Vector3(0, 29, -44), Vector3(182, 41, 5), "#8c806c")
	for end in [-1, 1]:
		_box(roofs, anchor + Vector3(end * 92, 29, 0), Vector3(5, 41, 89), "#a5947c")
		_box(roofs, anchor + Vector3(end * 61, 29, 44), Vector3(60, 40, 4), "#a9947c")
		_box(roofs, anchor + Vector3(end * 62, 29, 47), Vector3(42, 22, 4), "#e4a75f", Vector3.ZERO, true)
		for slat in range(4):
			_box(roofs, anchor + Vector3(end * 62 - 18 + 12 * slat, 29, 49), Vector3(2, 23, 2.5), "#473629")
		_box(roofs, anchor + Vector3(end * 62, 29, 49), Vector3(44, 1.8, 2.5), "#473629")
		_box(roofs, anchor + Vector3(end * 19, 30, 49), Vector3(16, 37, 2), "#684833")
		for corner in [Vector2(-93, 46), Vector2(93, 46), Vector2(-93, -46), Vector2(93, -46)]:
			if signf(corner.x) == end:
				_box(roofs, anchor + Vector3(corner.x, 30, corner.y), Vector3(6, 44, 6), "#4a352a")
		var pitch := float(end) * 0.38
		_box(roofs, anchor + Vector3(0, 58, end * 29), Vector3(223, 5, 64), "#303c48", Vector3(pitch, 0, 0))
		for i in range(17):
			_box(roofs, anchor + Vector3(-105 + 13 * i, 61, end * 29), Vector3(2.5, 2.8, 63), "#44515f", Vector3(pitch, 0, 0))
		_box(roofs, anchor + Vector3(0, 48, end * 58), Vector3(227, 5, 4), "#53515a")
	_box(roofs, anchor + Vector3(0, 72, 0), Vector3(229, 5, 9), "#465365")
	_box(roofs, anchor + Vector3(0, 44, 53), Vector3(42, 7, 18), "#54433a", Vector3(0.24, 0, 0))
	var lamp := OmniLight3D.new()
	lamp.position = anchor + Vector3(7, 23, 59)
	lamp.light_color = Color("#ffaf58")
	lamp.light_energy = 1.0
	lamp.omni_range = 100.0
	stage.add_child(lamp)

func _perimeter() -> void:
	# Contiguous octagonal wall approximates the existing oval attack line.
	var points := [Vector2(438,454), Vector2(389,444), Vector2(323,393), Vector2(315,355), Vector2(363,275), Vector2(427,250), Vector2(533,250), Vector2(597,275), Vector2(645,355), Vector2(637,393), Vector2(571,444), Vector2(522,454)]
	for i in range(points.size()):
		var a := plane(points[i])
		if i < points.size() - 1:
			var b := plane(points[i + 1])
			var offset := b - a
			var mid := (a+b)*0.5
			var angle := Vector3(0, atan2(-offset.z, offset.x), 0)
			_box(fence, mid + Vector3.UP*4, Vector3(offset.length()+1,8,12), "#6c6159", angle)
			_box(fence, mid + Vector3.UP*12, Vector3(offset.length()+1,11,7), "#544737", angle)
			_box(fence, mid + Vector3.UP*18, Vector3(offset.length()+1,3,11), "#837058", angle)
		_box(fence, a + Vector3.UP*10, Vector3(8,22,9), "#52463c")
	for x in [438.0, 522.0]:
		var gate := plane(Vector2(x, 454))
		_box(fence, gate + Vector3.UP*19, Vector3(9,38,10), "#5d4533")
		_box(fence, gate + Vector3.UP*42, Vector3(8,9,8), "#e4a75f", Vector3.ZERO, true)
		_box(fence, gate + Vector3.UP*48, Vector3(12,3,12), "#48434a")
	_box(fence, plane(Vector2(480,454), 35), Vector3(90,5,6), "#755940")
