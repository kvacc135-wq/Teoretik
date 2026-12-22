extends Control

const UiTheme = preload("res://scripts/ui/ui_theme.gd")

const GUTTER := 64.0
const COL_WIDTH := 74.0
const LINE_GAP := 18.0
const TOP_LINE_Y := 54.0
const BOTTOM_MARGIN := 14.0
const STRING_LABELS = ["1 · e", "2 · B", "3 · G", "4 · D", "5 · A", "6 · E"]

var columns: Array = []

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)
	_update_min_size()

func set_columns(value: Array) -> void:
	columns = value
	_update_min_size()
	queue_redraw()

func _update_min_size() -> void:
	var height = TOP_LINE_Y + 5.0 * LINE_GAP + BOTTOM_MARGIN
	var count = maxi(columns.size(), 1)
	custom_minimum_size = Vector2(GUTTER + float(count) * COL_WIDTH, height)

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
	var line_color = Color(0.42, 0.48, 0.58, 0.75)
	var line_right = maxf(GUTTER + float(columns.size()) * COL_WIDTH - 8.0, view_size.x - 12.0)
	for line in range(6):
		var y = TOP_LINE_Y + float(line) * LINE_GAP
		draw_line(Vector2(GUTTER, y), Vector2(line_right, y), line_color, 1.0, true)
		_draw_text_centered(font, str(STRING_LABELS[line]), GUTTER * 0.5 - 2.0, y + 4.0, 13, UiTheme.MUTED)

	for i in range(columns.size()):
		var column = columns[i]
		var center_x = GUTTER + (float(i) + 0.5) * COL_WIDTH
		var step_text = "Шаг %d" % int(column.get("step", i + 1))
		_draw_text_centered(font, step_text, center_x, 16.0, 11, UiTheme.MUTED)
		var tone = str(column.get("tone", "chord"))
		var label_color = UiTheme.CHORD_FG if tone == "chord" else UiTheme.SCALE_FG
		_draw_text_centered(font, str(column.get("top_label", "")), center_x, 36.0, 15, label_color)

		var cells = column.get("cells", [])
		for line in range(mini(6, cells.size())):
			var value = int(cells[line])
			if value < -1:
				continue
			var y = TOP_LINE_Y + float(line) * LINE_GAP
			var text = "×" if value == -1 else str(value)
			var text_color = UiTheme.MUTED
			if value >= 0:
				text_color = UiTheme.CHORD_FG if tone == "chord" else UiTheme.SCALE_FG
			draw_rect(Rect2(center_x - 11.0, y - 9.0, 22.0, 18.0), UiTheme.PANEL, true)
			_draw_text_centered(font, text, center_x, y + 5.0, 15, text_color)

func _draw_text_centered(font: Font, text: String, center_x: float, baseline_y: float, font_size: int, color: Color) -> void:
	if text == "":
		return
	var text_size = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
	draw_string(font, Vector2(center_x - text_size.x * 0.5, baseline_y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)
