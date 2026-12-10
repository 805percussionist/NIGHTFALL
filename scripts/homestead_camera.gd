extends Camera2D

@export var home_position := Vector2(480, 308)
@export var home_zoom := 0.74
@export var minimum_zoom := 0.65
@export var maximum_zoom := 3.0
@export var world_bounds := Rect2(0, 0, 960, 540)
@export var cinematic_speed := 2.0
var cinematic := false
var cinematic_target := Vector2.ZERO
var fingers: Dictionary = {}
var roof_visible := true
signal roof_visibility_changed(visible: bool)

func _ready() -> void:
	position_smoothing_enabled = true
	position_smoothing_speed = 8.0
	return_home()

func return_home() -> void:
	cinematic = false
	position = home_position
	set_zoom_level(home_zoom)

func set_zoom_level(value: float) -> void:
	zoom = Vector2.ONE * clampf(value, minimum_zoom, maximum_zoom)

func toggle_roof() -> void:
	roof_visible = not roof_visible
	roof_visibility_changed.emit(roof_visible)

func focus_cinematic(target: Vector2) -> void:
	cinematic_target = target.clamp(world_bounds.position, world_bounds.end)
	cinematic = true

func _process(delta: float) -> void:
	if cinematic:
		position = position.lerp(cinematic_target, 1.0 - exp(-cinematic_speed * delta))

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			fingers[event.index] = event.position
		else:
			fingers.erase(event.index)
	elif event is InputEventScreenDrag:
		cinematic = false
		if fingers.size() == 2 and fingers.has(event.index):
			var other: Vector2
			for index in fingers:
				if index != event.index:
					other = fingers[index]
			var previous: Vector2 = fingers[event.index]
			var old_distance := previous.distance_to(other)
			var new_distance: float = event.position.distance_to(other)
			if old_distance > 1.0:
				set_zoom_level(zoom.x * new_distance / old_distance)
		else:
			position = (position - event.relative / zoom).clamp(world_bounds.position, world_bounds.end)
		fingers[event.index] = event.position
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			set_zoom_level(zoom.x * 1.1)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			set_zoom_level(zoom.x / 1.1)
	elif event is InputEventMouseMotion and (event.button_mask & MOUSE_BUTTON_MASK_MIDDLE):
		cinematic = false
		position = (position - event.relative / zoom).clamp(world_bounds.position, world_bounds.end)
