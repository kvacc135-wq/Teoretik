extends Control

const UiTheme = preload("res://scripts/ui/ui_theme.gd")
const Loc = preload("res://scripts/i18n/loc.gd")

const GUTTER := 64.0
const COL_WIDTH := 74.0
const LINE_GAP := 18.0
const TOP_LINE_Y := 54.0
const BOTTOM_MARGIN := 14.0
const STRING_LABELS = ["1 · e", "2 · B", "3 · G", "4 · D", "5 · A", "6 · E"]

signal column_clicked(step_index: int)

var columns: Array = []
var clickable: bool = false

func _ready() -> void:
	_apply_mouse_mode()
	resized.connect(queue_redraw)
	_update_min_size()

func _apply_mouse_mode() -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS if clickable else Control.MOUSE_FILTER_IGNORE
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if clickable else Control.CURSOR_ARROW

func set_clickable(value: bool) -> void:
	clickable = value
	_apply_mouse_mode()

func _gui_input(event: InputEvent) -> void:
	if not clickable:
		return
	if not (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed):
		return
	var factor = _scale_factor()
	var gutter = GUTTER * factor
	var col_width = COL_WIDTH * factor
	if col_width <= 0.0 or event.position.x < gutter:
		return
	var index = int(floor((event.position.x - gutter) / col_width))
	if index < 0 or index >= columns.size():
		return
	accept_event()
	emit_signal("column_clicked", int(columns[index].get("step", index + 1)) - 1)

func _scale_factor() -> float:
	return clampf(UiTheme.font_scale, 0.5, 3.0)

func set_columns(value: Array) -> void:
	columns = value
	_update_min_size()
	queue_redraw()

func _update_min_size() -> void:
	var factor = _scale_factor()
	var height = (TOP_LINE_Y + 5.0 * LINE_GAP + BOTTOM_MARGIN) * factor
	var count = maxi(columns.size(), 1)
	custom_minimum_size = Vector2((GUTTER + float(count) * COL_WIDTH) * factor, height)

func _draw() -> void:
	var view_size = size
	if view_size.x <= 0.0 or view_size.y <= 0.0:
		return
	draw_rect(Rect2(Vector2.ZERO, view_size), UiTheme.PANEL, true)
	if columns.is_empty():
		return
	var font = get_theme_default_font()
	if font == null:
		return
	var factor = _scale_factor()
	var gutter = GUTTER * factor
	var col_width = COL_WIDTH * factor
	var line_gap = LINE_GAP * factor
	var top_line_y = TOP_LINE_Y * factor
	var line_color = Color(0.42, 0.48, 0.58, 0.75)
	var line_right = maxf(gutter + float(columns.size()) * col_width - 8.0 * factor, view_size.x - 12.0 * factor)
	var line_width = maxf(1.0, factor)
	for line in range(6):
		var y = top_line_y + float(line) * line_gap
		draw_line(Vector2(gutter, y), Vector2(line_right, y), line_color, line_width, true)
		_draw_text_centered(font, str(STRING_LABELS[line]), gutter * 0.5 - 2.0 * factor, y + 4.0 * factor, UiTheme.scaled_size(13), UiTheme.MUTED)

	var patch_width = 22.0 * factor
	var patch_height = 18.0 * factor
	for i in range(columns.size()):
		var column = columns[i]
		var center_x = gutter + (float(i) + 0.5) * col_width
		var step_text = Loc.t("Шаг {n}", "Step {n}", {"n": int(column.get("step", i + 1))})
		_draw_text_centered(font, step_text, center_x, 16.0 * factor, UiTheme.scaled_size(11), UiTheme.MUTED)
		var tone = str(column.get("tone", "chord"))
		var label_color = UiTheme.CHORD_FG if tone == "chord" else UiTheme.SCALE_FG
		_draw_text_centered(font, str(column.get("top_label", "")), center_x, 36.0 * factor, UiTheme.scaled_size(15), label_color)

		var cells = column.get("cells", [])
		for line in range(mini(6, cells.size())):
			var value = int(cells[line])
			if value < -1:
				continue
			var y = top_line_y + float(line) * line_gap
			var text = "×" if value == -1 else str(value)
			var text_color = UiTheme.MUTED
			if value >= 0:
				text_color = UiTheme.CHORD_FG if tone == "chord" else UiTheme.SCALE_FG
			draw_rect(Rect2(center_x - patch_width * 0.5, y - patch_height * 0.5, patch_width, patch_height), UiTheme.PANEL, true)
			_draw_text_centered(font, text, center_x, y + 5.0 * factor, UiTheme.scaled_size(15), text_color)

func _draw_text_centered(font: Font, text: String, center_x: float, baseline_y: float, font_size: int, color: Color) -> void:
	if text == "":
		return
	var text_size = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
	draw_string(font, Vector2(center_x - text_size.x * 0.5, baseline_y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)
