extends Node
## Mesh-only compound layer. The orthographic projection maps its ground back
## to the existing 2D combat coordinates; there are no collision/gameplay nodes.
const TILT := PI * 0.5
const ORIGIN := Vector2(480, 270)
const Y_SCALE := 1.0 # Direct overhead: 1 ground unit equals 1 gameplay unit.
var target: SubViewport
var stage: Node3D
var roofs: Node3D
var fence: Node3D
var view: Camera3D
var key: DirectionalLight3D
var fill: Environment
var coverage := Rect2()
var blocks := BoxMesh.new()
var needles := CylinderMesh.new()
var slabs := CylinderMesh.new()
var materials: Dictionary = {}
var village_bases: Node3D
var village_shells: Node3D
var village_batches: Dictionary = {}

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
	needles.top_radius = 0.18
	needles.bottom_radius = 0.5
	needles.height = 1.0
	needles.radial_segments = 7
	needles.rings = 1
	slabs.top_radius = 0.45
	slabs.bottom_radius = 0.5
	slabs.height = 1.0
	slabs.radial_segments = 6
	slabs.rings = 1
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
	key.light_color = Color("#ffe3c1").lerp(Color("#a8b9f2"), night)
	key.light_energy = lerpf(0.97, 0.51, night)
	fill.ambient_light_energy = lerpf(0.72, 0.49, night)
	roofs.visible = roof_visible
	if is_instance_valid(village_shells): village_shells.visible = roof_visible
	fence.visible = integrity > 0.0

func can_render() -> bool:
	return is_instance_valid(target) and coverage.size.y > 0.0 and DisplayServer.get_name() != "headless"

func render_on(canvas: Node2D) -> bool:
	if not can_render(): return false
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
	for gate in [Vector3(480,250,0), Vector3(645,350,PI*0.5), Vector3(315,350,PI*0.5)]:
		_dress_gate(Vector2(gate.x,gate.y),gate.z)

func _dress_gate(p: Vector2, yaw: float) -> void:
	var beam := Vector3(cos(yaw),0,-sin(yaw))
	var point := plane(p)
	var orientation := Vector3(0,yaw,0)
	_box(fence,point+Vector3.UP*21,Vector3(54,7,10),"#7b5b49",orientation)
	for direction in [-1.0,1.0]:
		var pillar: Vector3 = point+beam*24.0*float(direction)
		_box(fence,pillar+Vector3.UP*14,Vector3(8,27,9),"#54443c",orientation)
		_box(fence,pillar+Vector3.UP*29,Vector3(7,8,7),"#f0b972",orientation,true)
		_box(fence,pillar+Vector3.UP*34,Vector3(9,3,9),"#54443c",orientation)

func populate_village(placements: Array[Dictionary]) -> void:
	if is_instance_valid(village_bases): return
	village_bases = Node3D.new()
	village_bases.name = "VillageRooms"
	stage.add_child(village_bases)
	village_shells = Node3D.new()
	village_shells.name = "VillageShells"
	stage.add_child(village_shells)
	for placement in placements:
		_village_house(placement)
	_dress_quarters()
	for group in village_batches.values():
		var geometry := MultiMesh.new()
		geometry.transform_format = MultiMesh.TRANSFORM_3D
		geometry.mesh = needles if group.shape == 1 else (slabs if group.shape == 2 else blocks)
		geometry.instance_count = group.parts.size()
		for index in range(geometry.instance_count):
			geometry.set_instance_transform(index, group.parts[index])
		var draw := MultiMeshInstance3D.new()
		draw.multimesh = geometry
		draw.material_override = _material(group.hex, group.glow)
		var container := village_shells if bool(group.shell) else village_bases
		container.add_child(draw)
	village_batches.clear()

func _village_box(shell: bool, entry: Transform3D, pos: Vector3, size: Vector3, hex: String, slope := 0.0, glow := false, shape := 0) -> void:
	var tag := "%s:%s:%s:%s" % [shell, glow, hex, shape]
	if not village_batches.has(tag):
		village_batches[tag] = {"shell":shell, "hex":hex, "glow":glow, "shape":shape, "parts":[]}
	var primitive := Transform3D(Basis(Vector3.RIGHT, slope).scaled_local(size), pos)
	village_batches[tag].parts.append(entry * primitive)

func _village_house(placement: Dictionary) -> void:
	var variant := int(placement.variant) % 4
	var size := float(placement.w)
	var foot: Vector2 = placement.pos
	# The original placement marks the centre of the front of the building.
	var yaw := float(placement.side) * -0.13
	var bezel := Transform3D(Basis(Vector3.UP, yaw).scaled_local(Vector3.ONE * size), plane(foot) - Vector3(0, 0, size*0.25))
	var wall_height: float = [0.32, 0.43, 0.28, 0.37][variant]
	var pitch: float = [0.37, 0.51, 0.27, 0.43][variant]
	var facade: String = ["#a99178", "#b4a48c", "#80665a", "#9c8374"][variant]
	var roof_color: String = ["#384759", "#4f5868", "#62565a", "#525365"][variant]
	_village_box(false,bezel,Vector3(0,0.023,0),Vector3(0.92,0.046,0.55),"#6f665c")
	_village_box(false,bezel,Vector3(0,0.055,0),Vector3(0.84,0.03,0.48),"#88684f")
	_village_box(false,bezel,Vector3(-0.20,0.078,-0.055),Vector3(0.33,0.014,0.29),"#b19e75")
	_village_box(false,bezel,Vector3(0.22,0.125,-0.16),Vector3(0.24,0.11,0.105),"#634d42")
	_village_box(false,bezel,Vector3(0.19,0.10,0.08),Vector3(0.18,0.06,0.14),"#6f5643")
	_village_box(false,bezel,Vector3(0,0.112,-0.08),Vector3(0.026,0.12,0.31),"#79604c")
	_village_box(false,bezel,Vector3(0,0.027,0.303),Vector3(0.47,0.043,0.082),"#6f665c")
	var middle := 0.06 + wall_height * 0.5
	for side in [-1.0,1.0]:
		_village_box(true,bezel,Vector3(side*0.393,middle,0),Vector3(0.045,wall_height,0.49),facade)
		_village_box(true,bezel,Vector3(side*0.242,middle,0.233),Vector3(0.31,wall_height,0.049),facade)
		_village_box(true,bezel,Vector3(side*0.402,middle,0.26),Vector3(0.034,wall_height,0.036),"#624c44")
		if variant == 2 and side > 0: continue
		var window := Vector3(side*0.245,middle + 0.02,0.264)
		_village_box(true,bezel,window,Vector3(0.182,0.134,0.018),"#58473c")
		_village_box(true,bezel,window + Vector3(0,0,0.011),Vector3(0.153,0.105,0.011),"#ebb26b",0.0,true)
		_village_box(true,bezel,window + Vector3(0,0,0.021),Vector3(0.012,0.109,0.009),"#624c44")
		_village_box(true,bezel,window + Vector3(0,0,0.022),Vector3(0.158,0.011,0.009),"#624c44")
	_village_box(true,bezel,Vector3(0,middle,-0.23),Vector3(0.77,wall_height,0.046),facade)
	_village_box(true,bezel,Vector3(0,0.153,0.245),Vector3(0.176,0.196,0.058),"#634d42")
	var eaves := 0.065 + wall_height
	var roof_len: float = 0.35 if variant != 3 else 0.39
	for side in [-1.0,1.0]:
		var ridge := Vector3(0,eaves+sin(pitch)*roof_len*0.5,side*cos(pitch)*roof_len*0.5)
		_village_box(true,bezel,ridge,Vector3(0.97,0.033,roof_len),roof_color,side*pitch)
		if size > 57.0:
			for rib in range(7):
				_village_box(true,bezel,ridge+Vector3(-0.39+rib*0.13,0.023,0),Vector3(0.016,0.014,roof_len),roof_color,side*pitch)
	_village_box(true,bezel,Vector3(0,eaves+sin(pitch)*roof_len,0),Vector3(1.0,0.027,0.045),roof_color)
	if variant == 1:
		# Tall lodging house with a separate lower porch line.
		_village_box(true,bezel,Vector3(0,0.229,0.289),Vector3(0.86,0.031,0.19),roof_color,0.17)
	elif variant == 2:
		_village_box(true,bezel,Vector3(0.24,0.16,0.259),Vector3(0.22,0.13,0.027),"#624c44")
	elif variant == 3:
		# Market frontage with a cloth canopy and lanterns below it.
		_village_box(true,bezel,Vector3(0,0.253,0.31),Vector3(0.88,0.028,0.19),"#80565a",0.22)
		for side in [-1.0,1.0]:
			_village_box(true,bezel,Vector3(side*0.345,0.184,0.335),Vector3(0.041,0.054,0.041),"#ebb26b",0.0,true)

func _dress_quarters() -> void:
	# Mirrored frontage and four distinct districts. No collision nodes.
	var outbuildings := [Vector3(109,163,34),Vector3(260,112,37),Vector3(331,226,43),
		Vector3(124,255,38),Vector3(119,449,33),Vector3(249,513,41),
		Vector3(107,542,41),Vector3(344,580,43)]
	var stands := [Vector2(174,217),Vector2(265,221),Vector2(326,293),
		Vector2(175,497),Vector2(310,503),Vector2(124,600)]
	var woodland := [Vector2(72,111),Vector2(101,88),Vector2(143,98),Vector2(170,90),
		Vector2(318,104),Vector2(354,125),Vector2(371,180),Vector2(368,225),
		Vector2(80,204),Vector2(69,258),Vector2(135,280),Vector2(264,289),
		Vector2(326,412),Vector2(353,471),Vector2(388,503),Vector2(377,550),
		Vector2(129,420),Vector2(87,472),Vector2(77,517),Vector2(188,535),
		Vector2(68,583),Vector2(96,622),Vector2(168,625),Vector2(208,616),
		Vector2(233,599),Vector2(321,631),Vector2(378,625)]
	for side in [-1,1]:
		for i in range(outbuildings.size()):
			var p: Vector3 = outbuildings[i]
			_village_house({"pos":Vector2(p.x if side == -1 else 960.0-p.x,p.y), "w":p.z, "variant":(i+2)%4, "side":side})
		for i in range(woodland.size()):
			var p: Vector2 = woodland[i]
			var x := p.x if side == -1 else 960.0-p.x
			_cedar(Vector2(x,p.y),13.0 + float((i*7)%12))
		for i in range(stands.size()):
			var p: Vector2 = stands[i]
			var x := p.x if side == -1 else 960.0-p.x
			_street_kit(Vector2(x,p.y),i)

func _cedar(p: Vector2, w: float) -> void:
	var at := Transform3D(Basis.IDENTITY,plane(p))
	_village_box(false,at,Vector3(0,0.42,0),Vector3(w*1.46,0.7,w*1.17),"#39463e",0.0,false,2)
	_village_box(false,at,Vector3(0,w*0.33,0),Vector3(w*0.16,w*0.66,w*0.16),"#63574d",0.0,false,2)
	_village_box(false,at,Vector3(0,w*0.63,0),Vector3(w,w*0.58,w),"#304f46",0.0,false,1)
	_village_box(false,at,Vector3(-w*0.05,w*0.89,-w*0.04),Vector3(w*0.76,w*0.53,w*0.76),"#3c6254",0.0,false,1)
	_village_box(false,at,Vector3(-w*0.09,w*1.13,-w*0.07),Vector3(w*0.50,w*0.53,w*0.50),"#4b7262",0.0,false,1)

func _street_kit(p: Vector2, i: int) -> void:
	var at := Transform3D(Basis(Vector3.UP,0.24*(i%3-1)),plane(p))
	_village_box(false,at,Vector3(1,0.35,3),Vector3(31,0.6,24),"#504e45",0.0,false,2)
	_village_box(false,at,Vector3(-8,3,1),Vector3(9,6,10),"#806245")
	_village_box(false,at,Vector3(-7,7,-2),Vector3(7,3,7),"#a17c57")
	_village_box(false,at,Vector3(8,4,-1),Vector3(8,8,8),"#75645b",0.0,false,2)
	_village_box(false,at,Vector3(8,11,-6),Vector3(3,22,3),"#624c44")
	_village_box(false,at,Vector3(8,23,-6),Vector3(6,7,6),"#ebb26b",0.0,true)
	_village_box(false,at,Vector3(8,27,-6),Vector3(8,2.5,8),"#4d4652")
