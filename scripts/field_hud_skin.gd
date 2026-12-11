extends RefCounted
## One game atlas compiled from the approved kit pieces; no complete kits are bundled.
const ATLAS := preload("res://assets/hud/field-finish-atlas.png")
const PLATE := Rect2(0,0,128,128)
const INSET := Rect2(136,0,64,64)
const GAUGE := Rect2(0,140,256,28)
const FILL := Rect2(0,178,248,20)
const MENU := Rect2(0,222,252,58)
const BACK := Rect2(280,328,32,32)
const COMBAT_BUTTONS := {
	"normal":Rect2(210,0,160,56), "hover":Rect2(375,0,160,56),
	"pressed":Rect2(210,64,160,56), "disabled":Rect2(375,64,160,56),
}
const MENU_BUTTONS := {
	"normal":Rect2(270,222,176,40), "hover":Rect2(452,222,176,40),
	"pressed":Rect2(270,272,176,40), "disabled":Rect2(452,272,176,40),
}

static func crop(region: Rect2) -> AtlasTexture:
	var out := AtlasTexture.new()
	out.atlas = ATLAS
	out.region = region
	out.filter_clip = true
	return out

static func box(region: Rect2, edge: float, tint := Color.WHITE) -> StyleBoxTexture:
	var out := StyleBoxTexture.new()
	out.texture = crop(region)
	out.modulate_color = tint
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		out.set_texture_margin(side,edge)
		out.set_content_margin(side,0.0)
	return out

static func buttons(control: Button, menu: bool) -> void:
	var states := MENU_BUTTONS if menu else COMBAT_BUTTONS
	for state in states:
		control.add_theme_stylebox_override(state,box(states[state],12.0))
