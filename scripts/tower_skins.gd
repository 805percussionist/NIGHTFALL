extends RefCounted
## Visual-only skins for the occupied, x/z-aligned map pads.
const Lanes := preload("res://scripts/tower_lanes.gd")
const Defenses := preload("res://scripts/tower_defenses.gd")
const Prism := preload("res://scripts/prism_sweep.gd")
const MODELS := [
	preload("res://assets/turrets/arrow-tower.glb"),
	preload("res://assets/turrets/mortar-tower.glb"),
	preload("res://assets/turrets/frost-tower.glb"),
]
const LIGHTS := [Color("#E4B675"),Color("#F3A174"),Color("#8FE5FA"),Prism.COLOR]
var nodes: Dictionary = {}

func sync(layer: Node, slots: Dictionary) -> void:
	if not is_instance_valid(layer.stage): return
	for id in nodes.keys():
		if not slots.has(id):
			nodes[id].node.queue_free()
			nodes.erase(id)
	for id in slots:
		var state: Dictionary = slots[id]
		var key := Vector3i(int(state.type),int(state.tier),int(state.get("finish",0)))
		if nodes.has(id) and nodes[id].key == key:
			continue
		if nodes.has(id):
			nodes[id].node.hide()
			nodes[id].node.queue_free()
		nodes[id] = {"node":_place(layer,id,key.x,key.y,key.z),"key":key}

func _place(layer: Node, id: int, kind: int, tier: int, finish: int) -> Node3D:
	var anchor := Node3D.new()
	anchor.name = "TurretSkin_%d_T%d" % [id,tier]
	layer.stage.add_child(anchor)
	anchor.position = layer.plane(Lanes.pad_position(id),0.5)
	var model: Node3D
	if kind == Prism.KIND:
		model = prism_mount(tier,finish)
	else:
		var packed: PackedScene = MODELS[kind]
		model = packed.instantiate() as Node3D
	anchor.add_child(model)
	var bound := AABB()
	var found := false
	var accent: Color = LIGHTS[kind] if finish == 0 else Defenses.FINISH_COLORS[finish]
	anchor.set_meta("finish",finish)
	var candidates := model.find_children("*","MeshInstance3D",true,false)
	if model is MeshInstance3D: candidates.push_front(model)
	for child in candidates:
		var surface: MeshInstance3D = child
		var box: AABB = (anchor.global_transform.affine_inverse()*surface.global_transform)*surface.get_aabb()
		bound = bound.merge(box) if found else box
		found = true
		if finish > 0 and surface.mesh != null:
			for index in range(surface.mesh.get_surface_count()):
				var original := surface.get_active_material(index) as BaseMaterial3D
				if original == null: continue
				var tint := original.duplicate() as BaseMaterial3D
				if tint == null: continue
				var lacquer: Color = Defenses.FINISH_TINTS[finish]
				tint.albedo_color = tint.albedo_color*Color.WHITE.lerp(lacquer,0.76)
				tint.roughness = minf(tint.roughness,0.61)
				surface.set_surface_override_material(index,tint)
	if found:
		var factor := (22.0+1.6*float(tier-1))/maxf(0.05,maxf(bound.size.x,bound.size.z))
		model.scale *= factor
		var center := bound.get_center()
		model.position -= Vector3(center.x,bound.position.y,center.z)*factor
	# A base collar and one to three bright corner lamps read from overhead.
	var footing := MeshInstance3D.new()
	var collar := CylinderMesh.new()
	collar.top_radius = 16.0+float(tier-1)*1.6
	collar.bottom_radius = collar.top_radius+1.0
	collar.height = 1.8
	collar.radial_segments = 12
	footing.mesh = collar
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("#454853").lerp(accent,0.23+float(tier-1)*0.11)
	material.roughness = 0.86
	footing.material_override = material
	anchor.add_child(footing)
	footing.position.y = -0.6
	var glow := StandardMaterial3D.new()
	glow.albedo_color = accent
	glow.emission_enabled = true
	glow.emission = accent
	glow.emission_energy_multiplier = 0.75
	var marker := BoxMesh.new()
	marker.size = Vector3(3.0,2.4,3.0)
	for t in range(tier):
		var pip := MeshInstance3D.new()
		pip.mesh = marker
		pip.material_override = glow
		anchor.add_child(pip)
		pip.position = Vector3((float(t)-float(tier-1)/2.0)*5.0,1.5,15.2)
	return anchor

func prism_mount(tier: int, finish: int) -> Node3D:
	# Original low-poly prop, not a modified third-party mesh.
	var model := Node3D.new()
	var frame := StandardMaterial3D.new()
	frame.albedo_color = Color("#343247") if finish == 0 else Color("#353342").lerp(Defenses.FINISH_TINTS[finish],0.36)
	frame.metallic = 0.22
	var gem := StandardMaterial3D.new()
	gem.albedo_color = Color("#c4a6fa") if finish == 0 else Defenses.FINISH_COLORS[finish]
	gem.emission_enabled = true
	gem.emission = gem.albedo_color
	gem.emission_energy_multiplier = 0.43
	var ring := CylinderMesh.new()
	ring.top_radius = 9.0
	ring.bottom_radius = 11.0
	ring.height = 3.5
	ring.radial_segments = 8
	_prism_component(model,ring,frame,Vector3(0,1.8,0))
	var lens := SphereMesh.new()
	lens.radius = 5.6+float(tier-1)*0.42
	lens.height = 13.5
	lens.radial_segments = 4
	lens.rings = 2
	_prism_component(model,lens,gem,Vector3(0,8.0,0)).rotation.y = PI/4.0
	for i in range(3):
		var bearing := float(i)*TAU/3.0
		var fin := BoxMesh.new()
		fin.size = Vector3(2.8,8,3.0)
		var blade := _prism_component(model,fin,frame,Vector3(cos(bearing)*7,5.0,sin(bearing)*7))
		blade.rotation.y = bearing
	return model

func _prism_component(parent: Node3D, mesh: Mesh, paint: Material, position: Vector3) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = paint
	parent.add_child(node)
	node.position = position
	return node
