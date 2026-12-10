extends SceneTree
const Layer := preload("res://scripts/compound_meshes.gd")
const Skins := preload("res://scripts/tower_skins.gd")
const Lanes := preload("res://scripts/tower_lanes.gd")
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	var stage := Layer.new()
	root.add_child(stage)
	var skins := Skins.new()
	skins.sync(stage,{0:{"type":0,"tier":1},2:{"type":1,"tier":2},6:{"type":2,"tier":3}})
	assert(skins.nodes.size() == 3)
	for id in skins.nodes:
		var instance: Node3D = skins.nodes[id].node
		assert(instance.position.is_equal_approx(stage.plane(Lanes.pad_position(id),0.5)))
		assert(instance.find_children("*","MeshInstance3D",true,false).size() >= 3)
	var old: Node3D = skins.nodes[2].node
	skins.sync(stage,{2:{"type":1,"tier":3}})
	assert(skins.nodes.size() == 1 and skins.nodes[2].node != old)
	stage.free()
	print("Nightfall turret visuals: actual three meshes and tier geometry mount on the correct pads.")
	quit()
