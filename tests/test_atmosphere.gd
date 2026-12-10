extends SceneTree
const Look := preload("res://scripts/atmosphere_art.gd")
const State := preload("res://scripts/battle_atmosphere.gd")

class Stage extends Node2D:
	var look := Look.new()
	var air := State.new()
	var draws := 0
	func _draw() -> void:
		look.draw_sky(self,air)
		look.draw_land(self,air)
		draws += 1

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var scene := Stage.new()
	root.add_child(scene)
	scene.air.set_wave(1,false,0.0,0.0)
	assert(scene.look.sun_strength(scene.air) < 0.2)
	assert(scene.look.storm_flash(scene.air) == 0.0)
	scene.air.set_wave(1,true,0.0,0.0)
	assert(scene.look.sun_strength(scene.air) > 0.95)
	scene.queue_redraw()
	await process_frame
	await process_frame
	scene.air.set_wave(1,true,92.0,93.0)
	assert(scene.look.sun_strength(scene.air) < 0.05)
	var clear_fog: float = scene.look.fog_opacity(scene.air)
	assert(clear_fog > 0.04)
	scene.air.set_wave(2,true,92.0,93.0)
	assert(scene.look.fog_opacity(scene.air) > clear_fog)
	for wave in [2,3,4,5]:
		scene.air.set_wave(wave,true,92.0,12.28)
		scene.queue_redraw()
		await process_frame
		await process_frame
	assert(scene.look.storm_flash(scene.air) > 0.01)
	assert(scene.draws >= 5)
	print("Atmosphere passed: daylight, sunset, night, mist, rain, wind, and storm draw branches.")
	scene.queue_free()
	quit()
