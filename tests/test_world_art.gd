extends SceneTree
const World := preload("res://scripts/world_art.gd")

class Sample extends Node2D:
	var art := World.new()
	var drawn := 0
	func _draw() -> void:
		art.draw_landscape(self,0.0)
		art.draw_landscape(self,1.0)
		art.draw_road(self)
		art.draw_village(self)
		art.draw_village(self,false)
		art.draw_compound(self,Vector2(480,350),true)
		art.draw_compound(self,Vector2(480,350),false,1.0)
		art.draw_perimeter(self,Vector2(480,350),100.0)
		art.draw_perimeter(self,Vector2(480,350),43.0)
		art.draw_perimeter(self,Vector2(480,350),0.0)
		drawn += 1

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	assert(World.FACADES.get_size() == Vector2(384,288))
	assert(World.VILLAGE_ROOMS.get_size() == World.FACADES.get_size())
	assert(World.BASE.get_size() == Vector2(390,226))
	assert(World.ROOF.get_size() == World.BASE.get_size())
	assert(World.PROPS.get_size() == Vector2(384,192))
	var preview := Sample.new()
	root.add_child(preview)
	assert(preview.art.far_homes.size() == 14)
	assert(preview.art.stone_inlay.size() == 96)
	var styles: Dictionary = {}
	for entry in preview.art.far_homes:
		styles[entry.variant] = true
	assert(styles.size() == 4)
	preview.queue_redraw()
	await process_frame
	await process_frame
	assert(preview.drawn >= 1)
	var game := preload("res://scenes/homestead.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.sound.muted = true
	assert(game.apply_command("new_campaign"))
	var prior: bool = game.camera.roof_visible
	var balance: int = game.cash
	var wall: float = game.wall
	assert(game.apply_command("roof"))
	assert(game.camera.roof_visible != prior)
	assert(game.cash == balance and game.wall == wall)
	assert(game.apply_command("roof"))
	assert(game.camera.roof_visible == prior)
	game.queue_redraw()
	await process_frame
	await process_frame
	root.remove_child(game)
	game.free()
	preview.free()
	print("World smoke passed: all atlases, 14 facades/4 variants, roof states/command, and intact/worn/breached perimeter draw paths.")
	quit()
