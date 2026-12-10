extends CanvasLayer
signal command(action: String)
const GOLD := Color("#f4c494")
const WHITE := Color("#edf1ef")
const SOFT := Color("#a9bac0")
const RED := Color("#ea8174")
const JADE := Color("#89b7a5")
const EDGE := Color("#5a5147")
const DARK := Color("#121a20")
const TITLES := ["Gatehouse", "Armory", "Infirmary", "Workshop", "Veranda"]
const BENEFITS := ["Restores the perimeter", "Raises shot damage", "Adds damage resistance", "More supplies per clear", "Reinforces the perimeter"]
var tray := ""
var cinematic := false
var ui := Control.new()
var restore: Button
var readout := {}
var tools := {}
var build_buttons: Array[Button] = []
var build_progress: Array[ProgressBar] = []
var pages := {}
var report: Label
var resume: Button
const ICON_ROOT := "res://assets/hud/"
var ui_theme := Theme.new()

func style(fill: Color, stroke: Color, strong := false) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = stroke
	box.set_border_width_all(1)
	box.border_width_top = 2 if strong else 1
	box.set_corner_radius_all(6)
	box.content_margin_left = 8
	box.content_margin_right = 8
	return box

func place(node: Control, rect: Rect2, target: Node = null) -> void:
	(target if target != null else ui).add_child(node)
	node.position = rect.position
	node.size = rect.size

func slab(rect: Rect2, target: Node = null) -> Panel:
	var frame := Panel.new()
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_theme_stylebox_override("panel", style(Color("#10171df5"), EDGE, true))
	place(frame, rect, target)
	return frame

func label(rect: Rect2, caption: String, size_px: int, tint := WHITE, target: Node = null) -> Label:
	var out := Label.new()
	out.mouse_filter = Control.MOUSE_FILTER_IGNORE
	out.text = caption
	out.add_theme_font_size_override("font_size", size_px)
	out.add_theme_color_override("font_color", tint)
	place(out, rect, target)
	return out

func button(rect: Rect2, caption: String, action: String, target: Node = null) -> Button:
	var out := Button.new()
	out.text = caption
	out.add_theme_font_size_override("font_size", 15)
	out.add_theme_color_override("font_color", WHITE)
	out.add_theme_color_override("font_disabled_color", Color("#8b979a"))
	out.add_theme_stylebox_override("normal", style(DARK, EDGE))
	out.add_theme_stylebox_override("hover", style(Color("#243138"), GOLD, true))
	out.add_theme_stylebox_override("pressed", style(Color("#434035"), GOLD, true))
	out.add_theme_stylebox_override("focus", style(Color(0,0,0,0), JADE))
	out.add_theme_stylebox_override("disabled", style(Color("#171d22"), Color("#3c474b")))
	out.pressed.connect(func(): command.emit(action))
	place(out, rect, target)
	tools[action] = out
	return out

func meter(rect: Rect2, tint: Color, target: Node = null) -> ProgressBar:
	var out := ProgressBar.new()
	out.mouse_filter = Control.MOUSE_FILTER_IGNORE
	out.show_percentage = false
	out.add_theme_stylebox_override("background", style(Color("#26333a"), DARK))
	out.add_theme_stylebox_override("fill", style(tint, tint))
	place(out, rect, target)
	return out

func page(name_key: String, caption: String) -> Panel:
	var out := slab(Rect2(184,104,592,334))
	label(Rect2(18,13,428,30), caption, 23, GOLD, out)
	button(Rect2(476,9,100,42), "Close", "close_" + name_key, out)
	pages[name_key] = out
	out.hide()
	return out

func icon(rect: Rect2, key: String, target: Node = null) -> void:
	var asset := ICON_ROOT + key + ".svg"
	if not ResourceLoader.exists(asset): return
	var tile := TextureRect.new()
	tile.texture = load(asset)
	tile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tile.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tile.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	place(tile,rect,target)

func _ready() -> void:
	add_child(ui)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_theme.default_font_size = 16
	ui.theme = ui_theme
	slab(Rect2(12,10,419,79))
	slab(Rect2(705,10,243,79))
	slab(Rect2(334,397,292,58))
	var plate := TextureRect.new()
	plate.texture = load(ICON_ROOT+"nightfall-plate.svg")
	plate.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	place(plate,Rect2(334,397,292,58))
	label(Rect2(28,19,181,18), "N I G H T F A L L", 14, GOLD)
	readout.wave = label(Rect2(26,41,205,28), "", 22)
	readout.phase = label(Rect2(224,21,205,24), "", 17, GOLD)
	readout.threat = label(Rect2(224,48,220,22), "", 14, SOFT)
	readout.supplies = label(Rect2(447,399,141,31), "", 25)
	readout.health = label(Rect2(368,426,106,18), "", 15)
	readout.wall = label(Rect2(508,426,112,18), "", 15)
	readout.hp_bar = meter(Rect2(347,446,112,6), JADE)
	readout.wall_bar = meter(Rect2(502,446,111,6), GOLD)
	readout.right = label(Rect2(716,19,210,20),"",14,GOLD)
	readout.right_two = label(Rect2(716,47,221,21),"",14,SOFT)
	readout.weather = label(Rect2(710,92,241,22),"",14,GOLD)
	readout.notice = label(Rect2(24,91,650,23), "", 15, GOLD)
	slab(Rect2(12,450,936,80))
	readout.loadout = label(Rect2(25,456,686,21), "", 14, SOFT)
	button(Rect2(24,480,134,42), "Patrol post", "patrol")
	button(Rect2(166,480,142,42), "Medkit · 15", "heal")
	button(Rect2(316,480,148,42), "Repair · 20", "repair")
	button(Rect2(472,480,134,42), "Operations", "build").icon = load(ICON_ROOT+"hammer.svg")
	button(Rect2(614,480,118,42), "Camera", "camera").icon = load(ICON_ROOT+"camera.svg")
	button(Rect2(740,480,196,42), "Deploy next night", "primary")
	var operations := page("build", "Operations / Construction")
	label(Rect2(18,49,550,21), "Improvements finish during combat. Each has five tiers.", 14, SOFT, operations)
	for i in range(TITLES.size()):
		var y := float(78 + 48*i)
		build_buttons.append(button(Rect2(18,y,295,42), "", "build_%d" % i, operations))
		label(Rect2(330,y+2,230,18), BENEFITS[i], 13, SOFT, operations)
		build_progress.append(meter(Rect2(330,y+24,226,10), JADE, operations))
	var cam := page("camera", "Field camera")
	label(Rect2(18,56,550,27), "Drag to pan, pinch to zoom. Home restores the view.", 16, SOFT, cam)
	button(Rect2(20,108,158,50), "Zoom in", "zoom_in", cam)
	button(Rect2(190,108,158,50), "Zoom out", "zoom_out", cam)
	button(Rect2(360,108,178,50), "Home", "home", cam)
	button(Rect2(20,172,158,50), "Hide roof", "roof", cam)
	button(Rect2(190,172,158,50), "Cinematic", "cinema", cam)
	var kit := page("kit", "Field upgrades")
	button(Rect2(20,80,270,48), "Shot damage +6 · 25", "damage", kit)
	button(Rect2(20,140,270,48), "Faster cycle · 30", "rate", kit)
	button(Rect2(20,200,270,48), "Armor +8% · 35", "armor", kit)

	button(Rect2(18,398,142,45), "Upgrades", "kit")
	button(Rect2(800,398,141,45), "Report", "report")
	icon(Rect2(429,407,16,16),"coins")
	icon(Rect2(346,429,15,15),"heart")
	icon(Rect2(488,429,15,15),"shield")
	tools.kit.icon = load(ICON_ROOT+"crosshair.svg") if ResourceLoader.exists(ICON_ROOT+"crosshair.svg") else null
	tools.report.icon = load(ICON_ROOT+"file-text.svg") if ResourceLoader.exists(ICON_ROOT+"file-text.svg") else null
	icon(Rect2(928,16,14,14),"flag")
	var debrief := page("report", "After action / Night report")
	report = label(Rect2(22,66,542,180), "", 20, WHITE, debrief)
	button(Rect2(22,264,220,48), "Continue to prep", "close_report", debrief)
	var start := page("title", "NIGHTFALL / The lantern line")
	tools.close_title.hide()
	label(Rect2(21,77,535,47),"Fifty nights. One mountain village.",24,WHITE,start)
	label(Rect2(21,132,535,39),"Hold the perimeter and keep the homestead standing.",16,SOFT,start)
	button(Rect2(21,228,230,56),"New campaign","new_campaign",start)
	button(Rect2(271,228,230,56),"Continue checkpoint","continue",start)
	var lost := page("defeat", "The lanterns went out")
	tools.close_defeat.hide()
	label(Rect2(21,72,535,60),"The homestead fell. Your last preparation checkpoint is intact.",16,SOFT,lost)
	button(Rect2(22,167,245,50),"Retry from preparation","retry",lost)
	button(Rect2(291,167,220,50),"Return to title","title",lost)
	var pause := page("pause", "Shift paused")
	label(Rect2(22,64,540,62), "Combat is held until you resume.", 18, SOFT, pause)
	resume = button(Rect2(22,136,220,50), "Resume combat", "pause", pause)
	button(Rect2(262,136,285,50), "Exit to saved preparation", "exit_shift", pause)
	restore = Button.new()
	restore.text = "‹  Show HUD"
	restore.custom_minimum_size = Vector2(125,45)
	restore.add_theme_stylebox_override("normal", style(DARK, EDGE))
	restore.pressed.connect(func(): command.emit("cinema"))
	place(restore, Rect2(821,12,125,45), self)
	restore.hide()

func show_page(key: String) -> void:
	tray = key
	for id in pages:
		pages[id].visible = id == key

func show_cinematic(on: bool) -> void:
	cinematic = on
	ui.visible = not on
	restore.visible = on

func sync(data: Dictionary) -> void:
	if not data.active:
		tools.primary.release_focus()
	tools.heal.tooltip_text = "Spend 15 supplies to restore up to 35 home health."
	tools.repair.tooltip_text = "Spend 20 supplies to restore up to 40 perimeter integrity."
	readout.wave.text = "NIGHT %02d / 50" % data.wave
	readout.phase.text = data.phase.to_upper()
	readout.phase.modulate = RED if data.health <= 20 or data.wall <= 0 else WHITE
	readout.threat.text = data.threat
	readout.supplies.text = "%d CR" % data.cash
	readout.health.text = "HOME  %d%%" % ceili(data.health)
	readout.wall.text = "PERIMETER  %d%%" % ceili(data.wall)
	readout.hp_bar.value = data.health
	readout.wall_bar.value = data.wall
	readout.notice.text = data.notice
	readout.weather.text = data.weather if data.active else ""
	readout.right.text = "%d ON FIELD  ·  %d INBOUND" % [data.live,data.pending] if data.active else "NEXT NIGHT  /  %02d" % data.upcoming
	readout.right_two.text = "%d ELIMINATED   ·   %02d:%02d" % [data.kills,int(data.time)/60,int(data.time)%60] if data.active else data.weather
	tools.damage.disabled = data.cash < 25 or data.paused or data.over
	tools.rate.disabled = data.cash < 30 or data.rate <= 0.14 or data.paused or data.over
	tools.armor.disabled = data.cash < 35 or data.armor >= 0.64 or data.paused or data.over
	tools.report.disabled = data.report.is_empty() or data.paused
	readout.loadout.text = "DAMAGE  %d    /    GUARD  %d%%    /    PATROL  %d OF 8" % [data.damage, roundi(data.armor*100), data.post]
	tools.heal.disabled = data.cash < 15 or data.health >= 100 or data.over or data.paused
	tools.repair.disabled = data.cash < 20 or data.wall >= 100 or data.over or data.paused
	tools.patrol.disabled = data.over or data.paused
	tools.build.disabled = data.over or data.paused
	tools.primary.text = "Resume" if data.paused else ("Pause" if data.active else ("Campaign secured" if data.won else ("Shift lost" if data.over else "Deploy night %02d" % data.upcoming)))
	tools.primary.disabled = data.over or data.won
	tools.kit.disabled = data.over or data.paused
	tools.continue.disabled = not data.has_save
	tools.retry.disabled = not data.has_save
	tools.camera.disabled = data.paused
	tools.roof.text = "Hide roof" if data.roof else "Show roof"
	for i in range(TITLES.size()):
		var tier: int = data.tiers[i]
		var job: Dictionary = data.jobs.get(i, {})
		var price := 20 + tier*15
		var suffix := "MAX" if tier >= 5 else "%d CR" % price
		if not job.is_empty():
			suffix = "%ds left" % ceili(job.left)
		build_buttons[i].text = "%s  ·  %d/5  ·  %s" % [TITLES[i],tier,suffix]
		build_buttons[i].disabled = tier >= 5 or not job.is_empty() or data.cash < price or data.over
		build_progress[i].value = 0 if job.is_empty() else (1.0-job.left/job.duration)*100.0
	if not data.report.is_empty():
		var details: Dictionary = data.report
		report.text = "Night %02d  /  %d infected eliminated\n\nEarned   +%d CR      Spent   −%d CR      Net   %+d CR\nDamage dealt   %d      Damage taken   %d\nHome   %d%%      Perimeter   %d%%      Time   %.1fs" % [details.wave,details.kills,details.earned,details.spent,details.earned-details.spent,roundi(details.damage_dealt),roundi(details.damage_received),ceili(details.health),ceili(details.wall),details.elapsed_seconds]
