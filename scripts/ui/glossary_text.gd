extends RichTextLabel

const UiTheme = preload("res://scripts/ui/ui_theme.gd")
const HelpLink = preload("res://scripts/ui/help_link.gd")

var _segments: Array = []
var _link_ids: Array = []
var _base_hex: String = "ffffff"
var _hover_hex: String = "5b9cf5"
var _hovered_token: int = -1
var _rebuilding: bool = false
var _signals_connected: bool = false
var _hover_guard_until_ms: int = 0
var _on_help: Callable = Callable()

func setup(markup: String, base_size: int, base_color: Color, on_help: Callable, hover_color: Color = Color(0.357, 0.612, 0.961)) -> void:
	var parsed = HelpLink.parse_markup(markup)
	_segments = parsed["segments"]
	_link_ids = parsed["link_ids"]
	_base_hex = base_color.to_html(false)
	_hover_hex = hover_color.to_html(false)
	_on_help = on_help
	bbcode_enabled = true
	fit_content = true
	scroll_active = false
	selection_enabled = false
	context_menu_enabled = false
	meta_underlined = false
	autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mouse_filter = Control.MOUSE_FILTER_STOP
	add_theme_color_override("default_color", base_color)
	UiTheme.set_base_font_size(self, base_size)
	if not _signals_connected:
		_signals_connected = true
		meta_hover_started.connect(_on_meta_hover_started)
		meta_hover_ended.connect(_on_meta_hover_ended)
		meta_clicked.connect(_on_meta_clicked)
		mouse_exited.connect(_on_mouse_exited)
	_apply_hover(-1)

func _apply_hover(token: int) -> void:
	if _rebuilding:
		return
	_rebuilding = true
	_hovered_token = token
	if token >= 0:
		_hover_guard_until_ms = Time.get_ticks_msec() + 80
	text = HelpLink.compose_bbcode(_segments, _base_hex, _hover_hex, token)
	_rebuilding = false

func _on_meta_hover_started(meta) -> void:
	if _rebuilding:
		return
	var token = int(str(meta))
	if token == _hovered_token:
		return
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_apply_hover(token)

func _on_meta_hover_ended(meta) -> void:
	if _rebuilding:
		return
	if Time.get_ticks_msec() < _hover_guard_until_ms:
		return
	if int(str(meta)) == _hovered_token:
		mouse_default_cursor_shape = Control.CURSOR_ARROW
		_apply_hover(-1)

func _on_mouse_exited() -> void:
	if _rebuilding:
		return
	if _hovered_token != -1:
		mouse_default_cursor_shape = Control.CURSOR_ARROW
		_apply_hover(-1)

func _on_meta_clicked(meta) -> void:
	var token = int(str(meta))
	if token >= 0 and token < _link_ids.size() and _on_help.is_valid():
		_on_help.call(_link_ids[token])
