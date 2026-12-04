class_name DialogueStyle
extends RefCounted
## Shared look for every dialogue/message box (NPCs, portals).
## Change the colors here once and every box updates.

const BG_COLOR := Color(0.05, 0.09, 0.24, 0.92)     # deep blue, slightly see-through
const BORDER_COLOR := Color(0.45, 0.65, 1.0, 1.0)  # light blue edge


static func make_box() -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = BG_COLOR
	box.border_color = BORDER_COLOR
	box.set_border_width_all(2)
	box.set_corner_radius_all(6)
	box.content_margin_left = 16
	box.content_margin_right = 16
	box.content_margin_top = 10
	box.content_margin_bottom = 10
	return box


## Anchor a box to the bottom of the screen so it grows UPWARD as text wraps.
static func pin_to_bottom(panel: Control, side_margin: float = 48.0, bottom_margin: float = 10.0) -> void:
	panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	panel.offset_left = side_margin
	panel.offset_right = -side_margin
	panel.offset_bottom = -bottom_margin
	panel.offset_top = -bottom_margin
	panel.grow_vertical = Control.GROW_DIRECTION_BEGIN


## Re-fit the box to its text (call after changing the text), so it shrinks again
## after a long message.
static func fit_height(panel: Control) -> void:
	panel.offset_top = panel.offset_bottom
