extends CanvasLayer
signal command(action: String)
const TowerLanes := preload("res://scripts/tower_lanes.gd")
const Defenses := preload("res://scripts/tower_defenses.gd")
var tower_status: Label
var tower_cap: Label
var tower_quote: Label
var finish_status: Label
var tower_pad_buttons: Array[Button] = []
const GOLD := Color("#90d7f6")
const WARNING := Color("#ffc183")
const WHITE := Color("#edf1ef")
const SOFT := Color("#a9bac0")
const RED := Color("#ea8174")
const JADE := Color("#89b7a5")
const EDGE := Color("#3c5769")
const DARK := Color("#111b26")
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
var build_states: Array[Label] = []
var upgrade_values := {}
var upgrade_states := {}
var upgrade_header: Label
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
	box.set_corner_radius_all(8)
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
	frame.add_theme_stylebox_override("panel", style(Color("#111d2af7"), EDGE, true))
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

func button(rect: Rect2, caption: String, action: String, target: Node = null, route := "") -> Button:
	var out := Button.new()
	out.alignment = HORIZONTAL_ALIGNMENT_CENTER
	out.text = caption
	out.add_theme_font_size_override("font_size", 15)
	out.add_theme_color_override("font_color", WHITE)
	out.add_theme_color_override("font_disabled_color", Color("#8b979a"))
	out.add_theme_stylebox_override("normal", style(DARK, EDGE))
	out.add_theme_stylebox_override("hover", style(Color("#213a4e"), GOLD, true))
	out.add_theme_stylebox_override("pressed", style(Color("#265473"), GOLD, true))
	out.add_theme_stylebox_override("focus", style(Color(0,0,0,0), Color("#b5efff"), true))
	out.add_theme_stylebox_override("disabled", style(Color("#171d22"), Color("#3c474b")))
	out.pressed.connect(func(): command.emit(action if route.is_empty() else route))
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
	slab(Rect2(326,393,308,60))
	var plate := TextureRect.new()
	plate.texture = load(ICON_ROOT+"nightfall-plate.svg")
	plate.modulate = Color("#bfdbf4")
	plate.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	place(plate,Rect2(326,393,308,60))
	label(Rect2(28,19,181,18), "N I G H T F A L L", 14, GOLD)
	readout.wave = label(Rect2(26,41,205,28), "", 22)
	readout.phase = label(Rect2(224,21,205,24), "", 17, GOLD)
	readout.threat = label(Rect2(224,48,220,22), "", 14, SOFT)
	readout.supplies = label(Rect2(326,397,308,29), "", 23)
	readout.supplies.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	readout.health = label(Rect2(365,423,107,18), "", 14)
	readout.wall = label(Rect2(502,423,122,18), "", 14)
	readout.hp_bar = meter(Rect2(345,443,118,6), JADE)
	readout.wall_bar = meter(Rect2(485,443,130,6), GOLD)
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
	var operations := page("build", "Homestead operations")
	label(Rect2(18,51,545,21), "Five construction tiers per station. Jobs advance during combat.", 14, SOFT, operations)
	for i in range(TITLES.size()):
		var y := float(77 + 45*i)
		var row := slab(Rect2(17,y,558,42),operations)
		label(Rect2(12,2,137,18), TITLES[i], 15, WHITE, row)
		label(Rect2(12,21,218,16), BENEFITS[i], 12, SOFT, row)
		build_states.append(label(Rect2(228,4,157,15), "", 12, GOLD, row))
		build_progress.append(meter(Rect2(228,25,145,7), JADE, row))
		build_buttons.append(button(Rect2(397,0,160,42), "", "build_%d" % i, row))
	button(Rect2(18,305,180,28), "Field upgrades", "ops_to_kit", operations, "kit")
	var cam := page("camera", "Field camera")
	label(Rect2(18,56,550,27), "Drag to pan, pinch to zoom. Home restores the view.", 16, SOFT, cam)
	button(Rect2(20,108,158,50), "Zoom in", "zoom_in", cam)
	button(Rect2(190,108,158,50), "Zoom out", "zoom_out", cam)
	button(Rect2(360,108,178,50), "Home", "home", cam)
	button(Rect2(20,172,158,50), "Hide roof", "roof", cam)
	button(Rect2(190,172,158,50), "Cinematic", "cinema", cam)
	_build_upgrade_console()
	_build_turret_console()
	_build_finish_console()

	button(Rect2(18,398,142,45), "Upgrades", "kit")
	button(Rect2(170,398,144,45), "Turrets", "turrets")
	button(Rect2(800,398,141,45), "Report", "report")
	icon(Rect2(355,402,16,16),"coins")
	icon(Rect2(346,424,14,14),"heart")
	icon(Rect2(484,424,14,14),"shield")
	tools.kit.icon = load(ICON_ROOT+"crosshair.svg") if ResourceLoader.exists(ICON_ROOT+"crosshair.svg") else null
	tools.report.icon = load(ICON_ROOT+"file-text.svg") if ResourceLoader.exists(ICON_ROOT+"file-text.svg") else null
	icon(Rect2(928,16,14,14),"flag")
	var debrief := page("report", "After action / Night report")
	report = label(Rect2(22,66,542,180), "", 20, WHITE, debrief)
	button(Rect2(22,264,220,48), "Continue to prep", "close_report", debrief)
	button(Rect2(350,264,220,48), "Deploy next night", "deploy_from_report", debrief, "deploy")
	var start := page("title", "NIGHT SHIFT TD / The lantern line")
	tools.close_title.hide()
	label(Rect2(21,77,535,47),"Fifty nights. One mountain village.",24,WHITE,start)
	label(Rect2(21,132,535,39),"Hold the perimeter and keep the homestead standing.",16,SOFT,start)
	label(Rect2(21,180,535,29),"Additional infected: vinish.dev · CC BY 4.0 · adapted",14,SOFT,start)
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

func _build_turret_console() -> void:
	var page_root := page("turrets","Lane emplacements")
	tower_status = label(Rect2(18,53,545,22),"",14,GOLD,page_root)
	for id in range(TowerLanes.PAD_COUNT):
		var control := button(Rect2(18.0+float(id)*69.0,82,64,43),TowerLanes.PAD_TAGS[id],"tower_pad_%d" % id,page_root)
		control.toggle_mode = true
		tower_pad_buttons.append(control)
	var hints := ["Rapid direct hit","Pack splash","Slow field","Charging sweep"]
	for kind in range(Defenses.NAMES.size()):
		var row := slab(Rect2(17+(kind%2)*281,134+floori(float(kind)/2.0)*65,275,58),page_root)
		label(Rect2(12,8,142,20),Defenses.NAMES[kind],16,Defenses.COLORS[kind],row)
		label(Rect2(12,32,140,16),hints[kind],12,SOFT,row)
		var purchase := button(Rect2(165,7,104,44),"Fit · %d CR" % Defenses.PRICES[kind],"tower_fit_%d" % kind,row)
		purchase.tooltip_text = Defenses.DESCRIPTIONS[kind]
	button(Rect2(17,277,200,40),"Upgrade turret","turret_upgrade",page_root)
	button(Rect2(228,277,140,40),"Finishes","tower_finishes",page_root)
	tower_cap = label(Rect2(382,277,173,21),"",12,GOLD,page_root)
	label(Rect2(382,300,190,17),"Invulnerable mounts",11,SOFT,page_root)
	label(Rect2(228,317,343,14),"Turret models: vinish.dev · CC BY 4.0",10,SOFT,page_root)
	tower_quote = label(Rect2(18,277,234,38),"",14,GOLD,page_root)
	tower_quote.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	tower_quote.hide()
	button(Rect2(264,271,125,44),"Cancel","tower_cancel",page_root).hide()
	button(Rect2(398,271,163,44),"Confirm","tower_confirm",page_root).hide()

func _build_finish_console() -> void:
	var panel := page("tower_finishes","Turret finishes")
	finish_status = label(Rect2(18,53,548,21),"",14,GOLD,panel)
	for finish in range(Defenses.FINISH_NAMES.size()):
		var row := slab(Rect2(17,85+finish*54,556,48),panel)
		var swatch := ColorRect.new()
		swatch.color = Defenses.FINISH_COLORS[finish]
		swatch.mouse_filter = Control.MOUSE_FILTER_IGNORE
		place(swatch,Rect2(13,12,20,23),row)
		label(Rect2(45,3,255,23),Defenses.FINISH_NAMES[finish],16,WHITE,row)
		label(Rect2(45,26,319,17),Defenses.FINISH_DETAILS[finish],12,SOFT,row)
		button(Rect2(397,0,159,48),"","tower_finish_%d" % finish,row)
	label(Rect2(18,270,549,40),"Appearance only. One purchase unlocks the finish for each pad on this run.",13,SOFT,panel)

func _sync_finish_console(data: Dictionary) -> void:
	var selected: int = data.turret_selected
	var state: Dictionary = data.turret_slots.get(selected,{})
	var blocked: bool = data.active or data.paused or data.over or state.is_empty()
	finish_status.text = "%s / %s" % [TowerLanes.PAD_TAGS[selected],Defenses.NAMES[state.type] if not state.is_empty() else "Place a turret first"]
	for finish in range(Defenses.FINISH_NAMES.size()):
		var control: Button = tools["tower_finish_%d" % finish]
		var equipped: bool = not state.is_empty() and finish == int(state.finish)
		var owned: bool = data.turret_finishes.has(finish)
		var price: int = Defenses.FINISH_PRICE[finish]
		control.text = "EQUIPPED" if equipped else ("Equip" if owned else "%d CR · unlock" % price)
		control.disabled = blocked or equipped or (not owned and int(data.cash) < price)

func _sync_turret_console(data: Dictionary) -> void:
	var occupied: Dictionary = data.turret_slots
	var selected: int = data.turret_selected
	var blocked: bool = data.active or data.over or data.paused
	var where: String = TowerLanes.PAD_TAGS[selected]
	var summary := "EMPTY · pick a turret type"
	if occupied.has(selected):
		var state: Dictionary = occupied[selected]
		summary = "%s  ·  TIER %d / %d" % [Defenses.NAMES[state.type],state.tier,Defenses.MAX_TIER]
	tower_status.text = "%s   /   %s    %s" % [where,summary,"(preparation only)" if blocked else ""]
	for i in range(tower_pad_buttons.size()):
		var pad := tower_pad_buttons[i]
		pad.text = "%s·%d" % [TowerLanes.PAD_TAGS[i],occupied[i].tier] if occupied.has(i) else TowerLanes.PAD_TAGS[i]
		pad.set_pressed_no_signal(selected == i)
	for kind in range(Defenses.NAMES.size()):
		var purchase: Button = tools["tower_fit_%d" % kind]
		purchase.disabled = blocked or occupied.has(selected) or int(data.cash) < Defenses.PRICES[kind]
	var upgrade: Button = tools.turret_upgrade
	var price: int = data.turret_price
	upgrade.text = "Upgrade · %d CR" % price if price >= 0 else ("MAXED" if occupied.has(selected) else "Upgrade turret")
	upgrade.disabled = blocked or price < 0 or price > int(data.cash)
	tools.tower_finishes.disabled = not occupied.has(selected)
	tower_cap.text = Defenses.CAP_NAMES[occupied[selected].type] if occupied.has(selected) else "Tier 3 unlocks a trait"
	if occupied.has(selected): tower_cap.tooltip_text = Defenses.CAP_DETAILS[occupied[selected].type]
	var proposal: Dictionary = data.get("pending_tower",{})
	var showing_quote: bool = not proposal.is_empty() and not blocked
	upgrade.visible = not showing_quote
	tools.tower_finishes.visible = not showing_quote
	tower_cap.visible = not showing_quote
	tower_quote.visible = showing_quote
	tools.tower_cancel.visible = showing_quote
	tools.tower_confirm.visible = showing_quote
	tools.tower_confirm.disabled = not showing_quote or int(data.cash) < int(proposal.get("price",0))
	if showing_quote:
		tower_quote.text = "%s on %s" % [Defenses.NAMES[proposal.type],TowerLanes.PAD_TAGS[proposal.pad]]
		tools.tower_confirm.text = "Confirm · %d CR" % proposal.price

func _build_upgrade_console() -> void:
	var kit := page("kit", "Field upgrades")
	upgrade_header = label(Rect2(18,51,550,24), "", 14, SOFT, kit)
	var definitions := [
		["damage", "Impact tuning", "Auto-fire damage per hit", "crosshair"],
		["rate", "Action cycling", "Seconds between auto-fire shots", "flag"],
		["armor", "Settlement armor", "Reduces damage after perimeter falls", "shield"],
	]
	for i in range(definitions.size()):
		var row := slab(Rect2(17,82+i*67,558,61),kit)
		var key: String = definitions[i][0]
		icon(Rect2(12,14,25,25),definitions[i][3],row)
		label(Rect2(46,8,266,20),definitions[i][1],17,WHITE,row)
		label(Rect2(46,35,266,16),definitions[i][2],12,SOFT,row)
		upgrade_values[key] = label(Rect2(282,7,129,21),"",16,GOLD,row)
		upgrade_states[key] = label(Rect2(282,34,132,15),"",12,SOFT,row)
		button(Rect2(414,8,131,45),"",key,row)
	button(Rect2(18,286,207,39),"Homestead operations","kit_to_ops",kit,"build")
	label(Rect2(244,295,318,18),"Purchases update your field statistics immediately.",12,SOFT,kit)

func _sync_upgrade(action: String, value: String, cost: int, data: Dictionary, capped: bool) -> void:
	var buy_button: Button = tools[action]
	var status_label: Label = upgrade_states[action]
	upgrade_values[action].text = value
	var difference: int = maxi(0,cost-int(data.cash))
	var temporary_lock: bool = bool(data.paused) or bool(data.over)
	buy_button.disabled = capped or temporary_lock or difference > 0
	buy_button.text = "MAXED" if capped else "%d CR" % cost
	status_label.text = "Max tier" if capped else ("Unavailable" if temporary_lock else ("Need +%d CR" % difference if difference > 0 else "Ready to purchase"))
	status_label.modulate = WARNING if not capped and difference > 0 else WHITE
	buy_button.tooltip_text = status_label.text

func _sync_upgrade_console(data: Dictionary) -> void:
	upgrade_header.text = "%d CR available   /   %s" % [data.cash,"Combat active" if data.active else "Preparation"]
	var cap_rate: bool = float(data.rate) <= 0.14
	var cap_armor: bool = float(data.armor) >= 0.64
	var effective_damage: float = float(data.damage)+(8.0 if int(data.tiers[4]) == 5 else 0.0)
	_sync_upgrade("damage","%d → %d" % [effective_damage,effective_damage+6.0],25,data,false)
	_sync_upgrade("rate","%.2f s" % data.rate if cap_rate else "%.2f → %.2f s" % [data.rate,maxf(0.14,float(data.rate)*0.83)],30,data,cap_rate)
	_sync_upgrade("armor","64%" if cap_armor else "%.0f → %.0f%%" % [float(data.armor)*100.0,minf(0.64,float(data.armor)+0.08)*100.0],35,data,cap_armor)

func show_page(key: String) -> void:
	tray = key
	for id in pages:
		pages[id].visible = id == key
	if pages.has(key):
		# Topmost CanvasItem and Control: earlier toolbar siblings cannot cover modal buttons.
		ui.move_child(pages[key],ui.get_child_count()-1)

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
	readout.notice.modulate = WARNING if String(data.notice).begins_with("SHELTER ALARM") else WHITE
	readout.weather.text = data.weather if data.active else ""
	readout.right.text = "%d ON FIELD  ·  %d INBOUND" % [data.live,data.pending] if data.active else "NEXT NIGHT  /  %02d" % data.upcoming
	readout.right_two.text = "%d ELIMINATED   ·   %02d:%02d" % [data.kills,int(data.time)/60,int(data.time)%60] if data.active else data.weather
	if tray == "turrets":
		_sync_turret_console(data)
	if tray == "tower_finishes":
		_sync_finish_console(data)
	tools.turrets.text = "Turrets · %d" % data.turret_slots.size()
	tools.turrets.disabled = data.over or data.paused
	if tray == "kit":
		_sync_upgrade_console(data)
	tools.report.disabled = data.report.is_empty() or data.paused
	readout.loadout.text = "DAMAGE  %d    /    GUARD  %d%%    /    PATROL  %d OF 8" % [data.damage, roundi(data.armor*100), data.post]
	tools.heal.disabled = data.cash < 15 or data.health >= 100 or data.over or data.paused
	tools.repair.disabled = data.cash < 20 or data.wall >= 100 or data.over or data.paused
	tools.patrol.disabled = data.over or data.paused
	tools.build.disabled = data.over or data.paused
	tools.primary.text = "Resume" if data.paused else ("Pause" if data.active else ("Campaign secured" if data.won else ("Shift lost" if data.over else "Deploy night %02d" % data.upcoming)))
	tools.primary.disabled = data.over or data.won
	tools.deploy_from_report.disabled = data.active or data.over or data.won or data.paused
	tools.kit.disabled = data.over or data.paused
	tools.continue.disabled = not data.has_save
	tools.retry.disabled = not data.has_save
	tools.camera.disabled = data.paused
	tools.roof.text = "Hide roof" if data.roof else "Show roof"
	for i in range(TITLES.size()):
		var tier: int = data.tiers[i]
		var job: Dictionary = data.jobs.get(i, {})
		var price := 20 + tier*15
		if tray != "build": continue
		var remaining: int = maxi(0,price-int(data.cash))
		var suffix := "%d CR" % price
		if tier >= 5: suffix = "MAXED"
		elif not job.is_empty(): suffix = "%ds LEFT" % ceili(float(job.left))
		elif remaining > 0: suffix = "NEED +%d CR" % remaining
		build_buttons[i].text = suffix
		build_buttons[i].disabled = tier >= 5 or not job.is_empty() or remaining > 0 or data.over or data.paused
		build_states[i].text = "TIER %d / 5  ·  %s" % [tier,"BUILDING" if not job.is_empty() else "READY" if tier < 5 else "COMPLETE"]
		build_progress[i].value = tier*20.0 if job.is_empty() else (1.0-float(job.left)/maxf(float(job.duration),0.001))*100.0
	if not data.report.is_empty():
		var details: Dictionary = data.report
		report.text = "Night %02d  /  %d infected eliminated\n\nEarned   +%d CR      Spent   −%d CR      Net   %+d CR\nDamage dealt   %d      Damage taken   %d\nHome   %d%%      Perimeter   %d%%      Time   %.1fs" % [details.wave,details.kills,details.earned,details.spent,details.earned-details.spent,roundi(details.damage_dealt),roundi(details.damage_received),ceili(details.health),ceili(details.wall),details.elapsed_seconds]
