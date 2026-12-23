extends RefCounted

const UiTheme = preload("res://scripts/ui/ui_theme.gd")
const Theory = preload("res://scripts/music/theory.gd")
const Loc = preload("res://scripts/i18n/loc.gd")

const LINK_PATTERN := "\\[\\[([a-zA-Z0-9_]+)\\|([^\\[\\]]+)\\]\\]"

static func parse_markup(source: String) -> Dictionary:
	var segments = []
	var link_ids = []
	var plain_parts = []
	var regex = RegEx.new()
	regex.compile(LINK_PATTERN)
	var cursor = 0
	for found in regex.search_all(source):
		if found.get_start() > cursor:
			var chunk = source.substr(cursor, found.get_start() - cursor)
			segments.append({"kind": "text", "text": chunk})
			plain_parts.append(chunk)
		var token = link_ids.size()
		var article_id = found.get_string(1)
		var label = found.get_string(2)
		segments.append({"kind": "link", "token": token, "article_id": article_id, "text": label})
		link_ids.append(article_id)
		plain_parts.append(label)
		cursor = found.get_end()
	if cursor < source.length():
		var tail = source.substr(cursor)
		segments.append({"kind": "text", "text": tail})
		plain_parts.append(tail)
	return {"segments": segments, "link_ids": link_ids, "plain_text": "".join(plain_parts)}

static func compose_bbcode(segments: Array, base_hex: String, hover_hex: String, hover_token: int) -> String:
	var parts = []
	for segment in segments:
		if str(segment["kind"]) == "text":
			parts.append(str(segment["text"]))
		else:
			var token = int(segment["token"])
			var color_hex = hover_hex if token == hover_token else base_hex
			parts.append("[url=%d][color=#%s]%s[/color][/url]" % [token, color_hex, str(segment["text"])])
	return "".join(parts)

static func markup_from_plain(text: String, terms: Dictionary) -> String:
	var result = text
	var keys = terms.keys()
	for i in range(keys.size()):
		for j in range(i + 1, keys.size()):
			if str(keys[j]).length() > str(keys[i]).length():
				var swap = keys[i]
				keys[i] = keys[j]
				keys[j] = swap
	var markers = []
	for i in range(keys.size()):
		var term = str(keys[i])
		if term == "":
			continue
		var marker = "@@HELPMARK%d@@" % i
		if result.find(term) < 0:
			continue
		result = result.replace(term, marker)
		markers.append({"marker": marker, "article_id": str(terms[keys[i]]), "text": term})
	for item in markers:
		result = result.replace(str(item["marker"]), "[[%s|%s]]" % [str(item["article_id"]), str(item["text"])])
	return result

static func _request(article_id: String, state) -> void:
	if state != null and state.has_method("request_help"):
		state.request_help(article_id)

static func make_link_button(text: String, base_size: int, base_color: Color, article_id: String, state, tooltip: String = "") -> LinkButton:
	var link = LinkButton.new()
	if tooltip == "":
		tooltip = Loc.t("Открыть справку", "Open help")
	link.text = text
	link.underline = LinkButton.UNDERLINE_MODE_NEVER
	link.focus_mode = Control.FOCUS_NONE
	link.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	link.add_theme_color_override("font_color", base_color)
	link.add_theme_color_override("font_hover_color", UiTheme.ACCENT)
	link.add_theme_color_override("font_pressed_color", UiTheme.ACCENT)
	link.add_theme_color_override("font_focus_color", base_color)
	link.tooltip_text = tooltip
	UiTheme.set_base_font_size(link, base_size)
	link.pressed.connect(_request.bind(article_id, state))
	return link

static func attach_chip_help(chip: PanelContainer, base_fg: Color, article_id: String, state, tooltip: String = "") -> void:
	var label = chip.get_child(0) as Label
	if label == null:
		return
	chip.mouse_filter = Control.MOUSE_FILTER_STOP
	chip.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	if tooltip != "":
		chip.tooltip_text = tooltip
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var hover_fg = base_fg.lerp(Color(1.0, 1.0, 1.0, 1.0), 0.55)
	chip.mouse_entered.connect(_on_chip_entered.bind(label, hover_fg))
	chip.mouse_exited.connect(_on_chip_exited.bind(label, base_fg))
	chip.gui_input.connect(_on_chip_input.bind(article_id, state))

static func make_help_chip(text: String, bg: Color, fg: Color, article_id: String, state, tooltip: String = "") -> PanelContainer:
	var chip = UiTheme.make_chip(text, bg, fg)
	attach_chip_help(chip, fg, article_id, state, tooltip)
	return chip

static func _on_chip_entered(label: Label, hover_fg: Color) -> void:
	label.add_theme_color_override("font_color", hover_fg)

static func _on_chip_exited(label: Label, base_fg: Color) -> void:
	label.add_theme_color_override("font_color", base_fg)

static func _on_chip_input(event: InputEvent, article_id: String, state) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		_request(article_id, state)

static func bind_label_help(label: Label, state) -> void:
	label.mouse_entered.connect(_on_label_entered.bind(label))
	label.mouse_exited.connect(_on_label_exited.bind(label))
	label.gui_input.connect(_on_label_input.bind(label, state))

static func set_label_help(label: Label, article_id: String, base_color: Color) -> void:
	label.set_meta("help_article", article_id)
	label.set_meta("help_base_color", base_color)
	label.set_meta("help_hover_color", base_color.lerp(Color(1.0, 1.0, 1.0, 1.0), 0.45))
	label.add_theme_color_override("font_color", base_color)
	if article_id != "":
		label.mouse_filter = Control.MOUSE_FILTER_STOP
		label.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		label.tooltip_text = Loc.t("Открыть справку", "Open help")
	else:
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.mouse_default_cursor_shape = Control.CURSOR_ARROW
		label.tooltip_text = ""

static func _on_label_entered(label: Label) -> void:
	if str(label.get_meta("help_article", "")) == "":
		return
	var hover_color = label.get_meta("help_hover_color", UiTheme.ACCENT)
	label.add_theme_color_override("font_color", hover_color)

static func _on_label_exited(label: Label) -> void:
	if not label.has_meta("help_base_color"):
		return
	var base_color = label.get_meta("help_base_color", UiTheme.TEXT)
	label.add_theme_color_override("font_color", base_color)

static func _on_label_input(event: InputEvent, label: Label, state) -> void:
	if not (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed):
		return
	var article_id = str(label.get_meta("help_article", ""))
	if article_id != "":
		_request(article_id, state)

static func article_for_interval(interval_name: String) -> String:
	var family = Theory.interval_family(interval_name)
	if family == "second":
		return "interval_second"
	if family == "third":
		return "interval_third"
	if family == "fourth":
		return "interval_fourth"
	if family == "fifth":
		return "interval_fifth"
	if family == "seventh":
		return "interval_seventh"
	if family == "root":
		return "chord_basics"
	return "interval_basics"
