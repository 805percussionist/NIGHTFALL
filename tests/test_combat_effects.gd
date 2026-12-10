extends SceneTree

const Effects := preload("res://scripts/combat_effects.gd")

func _initialize() -> void:
	var fx := Effects.new()
	var spark := Effects.SPARK.get_image()
	var smoke := Effects.SMOKE.get_image()
	if spark.get_width() > 128 or smoke.get_height() > 128 or not spark.detect_alpha() or not smoke.detect_alpha():
		push_error("Expected compact alpha art")
		quit(1)
		return
	for i in range(8):
		fx.emit(Vector2(i,20),Vector2.RIGHT)
	fx.emit(Vector2(12,20),Vector2.UP,true)
	if fx.active.size() != Effects.MAX_BURSTS or fx.active.front().at.x != 3.0:
		push_error("Expected bounded queue and oldest-first culling")
		quit(1)
		return
	fx.tick(0.30)
	if fx.active.size() != 1 or not fx.active.front().breach:
		push_error("Impact should expire before the breach cloud")
		quit(1)
		return
	fx.tick(0.55)
	if not fx.active.is_empty():
		push_error("Breach should expire")
		quit(1)
		return
	print("Combat effects: textures, budget, and two lifetimes verified")
	quit()
