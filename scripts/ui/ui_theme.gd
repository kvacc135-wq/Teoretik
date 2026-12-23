extends RefCounted

const BG = Color(0.086, 0.102, 0.133)
const PANEL = Color(0.133, 0.161, 0.216)
const PANEL_ALT = Color(0.165, 0.200, 0.267)
const PANEL_DARK = Color(0.110, 0.133, 0.176)
const TEXT = Color(0.910, 0.925, 0.953)
const MUTED = Color(0.604, 0.651, 0.722)
const ACCENT = Color(0.357, 0.612, 0.961)
const CHORD = Color(0.890, 0.702, 0.255)
const SCALE = Color(0.357, 0.612, 0.961)
const STABLE = Color(0.298, 0.686, 0.478)
const TENSION = Color(0.941, 0.541, 0.294)
const DANGER = Color(0.878, 0.365, 0.435)
const NEUTRAL = Color(0.482, 0.529, 0.596)

const CHORD_BG = Color(0.270, 0.220, 0.100)
const CHORD_FG = Color(1.000, 0.840, 0.480)
const SCALE_BG = Color(0.120, 0.190, 0.310)
const SCALE_FG = Color(0.720, 0.840, 1.000)
const STABLE_BG = Color(0.120, 0.240, 0.180)
const STABLE_FG = Color(0.640, 0.900, 0.740)
const TENSION_BG = Color(0.320, 0.190, 0.110)
const TENSION_FG = Color(1.000, 0.760, 0.550)
const DANGER_BG = Color(0.320, 0.150, 0.170)
const DANGER_FG = Color(1.000, 0.650, 0.700)
const ACCENT_BG = Color(0.120, 0.210, 0.360)
const ACCENT_FG = Color(0.760, 0.870, 1.000)
const PURPLE_BG = Color(0.220, 0.190, 0.310)
const PURPLE_FG = Color(0.840, 0.770, 1.000)
const BASE_FONT_SIZE := 15

static var font_scale: float = 1.0

static func scaled_size(base_size: int) -> int:
	return maxi(8, int(round(float(base_size) * font_scale)))

static func _theme_font_size_for(scale_value: float) -> int:
	return maxi(8, int(round(float(BASE_FONT_SIZE) * scale_value)))

static func _apply_theme_font_sizes(target_theme: Theme, normal_size: int) -> void:
	target_theme.default_font_size = normal_size
	for type_name in ["Button", "OptionButton", "CheckBox", "CheckButton", "ItemList", "TabContainer", "PopupMenu", "LineEdit", "SpinBox", "TooltipLabel", "MenuButton", "LinkButton"]:
		target_theme.set_font_size("font_size", type_name, normal_size)
	for item_name in ["normal_font_size", "bold_font_size", "italics_font_size", "bold_italics_font_size", "mono_font_size"]:
		target_theme.set_font_size(item_name, "RichTextLabel", normal_size)

static func make_theme() -> Theme:
	var theme = Theme.new()
	var font = SystemFont.new()
	font.font_names = PackedStringArray(["Segoe UI", "Arial", "Noto Sans"])
	var bold_font = SystemFont.new()
	bold_font.font_names = PackedStringArray(["Segoe UI", "Arial", "Noto Sans"])
	bold_font.font_weight = 600
	theme.default_font = font
	theme.set_font("normal_font", "RichTextLabel", font)
	theme.set_font("bold_font", "RichTextLabel", bold_font)
	theme.set_font("italics_font", "RichTextLabel", font)
	theme.set_font("bold_italics_font", "RichTextLabel", bold_font)
	theme.set_font("mono_font", "RichTextLabel", font)
	_apply_theme_font_sizes(theme, _theme_font_size_for(font_scale))
	theme.set_color("font_color", "Label", TEXT)
	theme.set_color("font_color", "Button", TEXT)
	theme.set_color("font_color", "OptionButton", TEXT)
	theme.set_color("font_color", "CheckButton", TEXT)
	theme.set_color("font_color", "ItemList", TEXT)
	theme.set_color("font_hover_color", "ItemList", Color(1, 1, 1, 1))
	theme.set_color("font_selected_color", "ItemList", Color(1, 1, 1, 1))
	theme.set_color("font_color", "LineEdit", TEXT)
	theme.set_stylebox("panel", "PanelContainer", panel_box(PANEL, 8, 12, 10))
	return theme

static func panel_box(bg: Color, radius: int = 8, pad_h: int = 12, pad_v: int = 10, border: Color = Color.TRANSPARENT, border_width: int = 0) -> StyleBoxFlat:
	var sb = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.corner_radius_top_left = radius
	sb.corner_radius_top_right = radius
	sb.corner_radius_bottom_left = radius
	sb.corner_radius_bottom_right = radius
	sb.content_margin_left = pad_h
	sb.content_margin_right = pad_h
	sb.content_margin_top = pad_v
	sb.content_margin_bottom = pad_v
	if border_width > 0 or border.a > 0.0:
		var bw = border_width
		if bw <= 0:
			bw = 1
		sb.border_color = border
		sb.border_width_left = bw
		sb.border_width_right = bw
		sb.border_width_top = bw
		sb.border_width_bottom = bw
	return sb

static func make_panel(bg: Color, pad_h: int = 12, pad_v: int = 10, radius: int = 8, border: Color = Color.TRANSPARENT, border_width: int = 0) -> PanelContainer:
	var panel = PanelContainer.new()
	panel.add_theme_stylebox_override("panel", panel_box(bg, radius, pad_h, pad_v, border, border_width))
	return panel

static func _apply_rich_text_size(control: RichTextLabel, pixel_size: int) -> void:
	for item_name in ["normal_font_size", "bold_font_size", "italics_font_size", "bold_italics_font_size", "mono_font_size"]:
		control.add_theme_font_size_override(item_name, pixel_size)

static func set_base_font_size(control: Control, base_size: int) -> void:
	control.set_meta("base_font_size", base_size)
	if control is RichTextLabel:
		_apply_rich_text_size(control as RichTextLabel, scaled_size(base_size))
	else:
		control.add_theme_font_size_override("font_size", scaled_size(base_size))

static func make_label(text: String = "", size: int = 15, color: Color = TEXT, auto_wrap: bool = true) -> Label:
	var label = Label.new()
	label.text = text
	set_base_font_size(label, size)
	label.add_theme_color_override("font_color", color)
	if auto_wrap:
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	else:
		label.autowrap_mode = TextServer.AUTOWRAP_OFF
	return label

static func make_chip(text: String, bg: Color, fg: Color, border: Color = Color.TRANSPARENT) -> PanelContainer:
	var chip = make_panel(bg, 9, 5, 6, border, 1)
	var label = make_label(text, 14, fg, false)
	chip.add_child(label)
	return chip

static func make_role_badge(text: String, role_key: String) -> PanelContainer:
	var colors = role_colors(role_key)
	return make_chip(text, colors[0], colors[1])

static func role_colors(role_key: String) -> Array:
	if role_key == "stable":
		return [STABLE_BG, STABLE_FG]
	if role_key == "tension":
		return [TENSION_BG, TENSION_FG]
	if role_key == "movement":
		return [SCALE_BG, SCALE_FG]
	if role_key == "unstable":
		return [DANGER_BG, DANGER_FG]
	if role_key == "color":
		return [PURPLE_BG, PURPLE_FG]
	return [PANEL_ALT, TEXT]

static func interval_colors(family: String) -> Array:
	if family == "second":
		return [Color(0.080, 0.250, 0.250), Color(0.550, 0.920, 0.860)]
	if family == "third":
		return [SCALE_BG, SCALE_FG]
	if family == "fourth":
		return [Color(0.110, 0.260, 0.160), Color(0.640, 0.910, 0.680)]
	if family == "fifth":
		return [Color(0.220, 0.160, 0.350), Color(0.840, 0.760, 1.000)]
	if family == "seventh":
		return [TENSION_BG, TENSION_FG]
	if family == "root":
		return [CHORD_BG, CHORD_FG]
	return [PANEL_ALT, TEXT]

static func clear_children(node: Node) -> void:
	for child in node.get_children():
		node.remove_child(child)
		child.queue_free()

static func apply_font_scale(root: Node, target_theme: Theme, scale_value: float) -> void:
	font_scale = clampf(scale_value, 0.5, 3.0)
	var normal_size = _theme_font_size_for(font_scale)
	if target_theme != null:
		_apply_theme_font_sizes(target_theme, normal_size)
	_refresh_node_font_sizes(root, normal_size)

static func _refresh_node_font_sizes(node: Node, normal_size: int) -> void:
	if node is Control:
		var control = node as Control
		var size_to_apply = normal_size
		if node.has_meta("base_font_size"):
			size_to_apply = scaled_size(int(node.get_meta("base_font_size")))
		if control is RichTextLabel:
			_apply_rich_text_size(control as RichTextLabel, size_to_apply)
		else:
			control.add_theme_font_size_override("font_size", size_to_apply)
	for child in node.get_children():
		_refresh_node_font_sizes(child, normal_size)
