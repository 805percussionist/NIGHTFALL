extends SceneTree
const Ingress := preload("res://scripts/ingress_map.gd")
const CameraScript := preload("res://scripts/homestead_camera.gd")
const Meshes := preload("res://scripts/compound_meshes.gd")

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	for pending in range(1,100):
		var counts := [0,0,0,0]
		for ticket in range(1,pending+1):
			counts[ticket%4] += 1
		for edge in range(4):
			assert(Ingress.count_queued(pending,edge) == counts[edge])
	var camera := CameraScript.new()
	var fit := Rect2(camera.home_position - Vector2(480,270)/camera.home_zoom, Vector2(960,540)/camera.home_zoom)
	var mesh := Meshes.new()
	for sample in range(80):
		var origins := Ingress.sample_origins()
		for edge in range(4):
			var arrived: Vector2 = origins[edge]
			var lane_start: Vector2 = Ingress.STARTS[edge]
			var lane_end: Vector2 = Ingress.ENDS[edge]
			assert(arrived.distance_to(Geometry2D.get_closest_point_to_segment(arrived,lane_start,lane_end)) < 0.001)
			assert(fit.has_point(arrived))
			var point := mesh.plane(arrived)
			assert(Vector2(point.x,point.z)+Meshes.ORIGIN == arrived)
	assert(is_equal_approx(Meshes.TILT,PI*0.5))
	camera.free()
	mesh.free()
	print("Overhead smoke passed: true vertical orientation, four unchanged spawn bands, default coverage, and queued counts.")
	quit()
