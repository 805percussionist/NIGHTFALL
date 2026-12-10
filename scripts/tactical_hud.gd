extends CanvasLayer
const AMBER := Color("#d6ae73")
const INK := Color("#151b20")
var hp_bar: ProgressBar
var wave_label: Label
var supply_label: Label
var defense_label: Label
func style(bg: Color, edge: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = edge
	s.set_border_width_all(1)
	s.set_corner_radius_all(5)
	s.content_margin_left = 12
	s.content_margin_right = 12
	return s
func panel(rect: Rect2) -> Panel:
	var p := Panel.new()
	p.position = rect.position
	p.size = rect.size
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel",style(Color(0.06,0.08,0.10,0.94),Color("#465057")))
	add_child(p)
	move_child(p,0)
	return p
func label_at(pos: Vector2, caption: String, font_size: int) -> Label:
	var l := Label.new()
	l.position = pos
	l.text = caption
	l.add_theme_font_size_override("font_size",font_size)
	l.add_theme_color_override("font_color",AMBER)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(l)
	return l
func _ready() -> void:
	panel(Rect2(12,10,936,76))
	panel(Rect2(12,452,936,76))
	label_at(Vector2(28,17),"NIGHTFALL  /  HOMESTEAD",15)
	wave_label = label_at(Vector2(28,40),"WAVE 00 / 50",23)
	supply_label = label_at(Vector2(580,27),"SUPPLIES",20)
	defense_label = label_at(Vector2(780,27),"DEFENSE",20)
	hp_bar = ProgressBar.new()
	hp_bar.position = Vector2(270,43)
	hp_bar.size = Vector2(280,18)
	hp_bar.show_percentage = false
	hp_bar.add_theme_stylebox_override("background",style(INK,Color("#465057")))
	hp_bar.add_theme_stylebox_override("fill",style(Color("#77967d"),Color("#77967d")))
	add_child(hp_bar)
	label_at(Vector2(270,17),"HOMESTEAD INTEGRITY",14)
	$Status.hide()
	$Report.position = Vector2(26,468)
	$Report.add_theme_font_size_override("font_size",16)
	$Report.add_theme_color_override("font_color",AMBER)
	for b in [$Next,$Upgrade]:
		b.add_theme_font_size_override("font_size",18)
		b.add_theme_color_override("font_color",AMBER)
		b.add_theme_stylebox_override("normal",style(INK,AMBER))
		b.add_theme_stylebox_override("hover",style(Color("#303b40"),AMBER))
		b.add_theme_stylebox_override("pressed",style(Color("#514735"),AMBER))
		b.add_theme_stylebox_override("disabled",style(INK,Color("#41474a")))
		b.size = Vector2(180,52)
	$Upgrade.position = Vector2(568,464)
	$Next.position = Vector2(756,464)
	$Next.text = "DEPLOY WAVE"
	$Upgrade.text = "FORTIFY  /  50"
func update_values(wave: int, health: float, cash: int, level: int) -> void:
	wave_label.text = "WAVE %02d / 50" % wave
	hp_bar.value = health
	supply_label.text = "SUPPLIES  %d" % cash
	defense_label.text = "DEFENSE  %d" % level
	if health <= 0:
		wave_label.text = "HOMESTEAD LOST"
