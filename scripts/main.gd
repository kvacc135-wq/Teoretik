extends Control

const UiTheme = preload("res://scripts/ui/ui_theme.gd")
const AppState = preload("res://scripts/app_state.gd")
const AudioService = preload("res://scripts/audio/audio_service.gd")
const MaterialTab = preload("res://scripts/ui/material_tab.gd")
const ModesTab = preload("res://scripts/ui/modes_tab.gd")
const DegreesTab = preload("res://scripts/ui/degrees_tab.gd")
const PhraseTab = preload("res://scripts/ui/phrase_tab.gd")
const GuitarTab = preload("res://scripts/ui/guitar_tab.gd")
const HelpTab = preload("res://scripts/ui/help_tab.gd")
const HelpLink = preload("res://scripts/ui/help_link.gd")
const MusicData = preload("res://scripts/music/music_data.gd")
const Theory = preload("res://scripts/music/theory.gd")

const SETTINGS_PATH := "user://settings.cfg"
const FONT_SCALE_MIN := 80
const FONT_SCALE_MAX := 160
const FONT_SCALE_DEFAULT := 100

var state = null
var audio = null
var tabs: TabContainer = null
var header_info: Label = null
var flat_toggle: CheckButton = null
var _chord_octave_opt: OptionButton = null
var _melody_octave_opt: OptionButton = null
var _help_tab = null
var _help_tab_index: int = -1
var _help_return_tab: int = -1
var _font_slider: HSlider = null
var _font_value_label: Label = null
var _font_scale_percent: int = 100
var tab_list: Array = []
var _syncing_header = false
var _refresh_queued = false

func _ready() -> void:
	_font_scale_percent = _load_font_scale()
	UiTheme.font_scale = float(_font_scale_percent) / 100.0
	get_window().min_size = Vector2i(1024, 700)
	theme = UiTheme.make_theme()
	state = AppState.new()
	audio = AudioService.new()
	add_child(audio)
	_build_ui()
	_sync_octave_controls()
	state.changed.connect(_on_state_changed)
	state.help_requested.connect(_on_help_requested)
	_refresh_header()

func _build_ui() -> void:
	var background = ColorRect.new()
	background.color = UiTheme.BG
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var margin = MarginContainer.new()
	add_child(margin)
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_top", 12)
	margin.add_theme_constant_override("margin_bottom", 12)

	var root_box = VBoxContainer.new()
	root_box.add_theme_constant_override("separation", 8)
	margin.add_child(root_box)

	var header = HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	root_box.add_child(header)

	var title = UiTheme.make_label("Теоретик", 26, UiTheme.TEXT, false)
	header.add_child(title)
	var subtitle = UiTheme.make_label("тональности, лады и фразы", 14, UiTheme.MUTED, false)
	header.add_child(subtitle)

	var spacer = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(spacer)

	var font_box = HBoxContainer.new()
	font_box.add_theme_constant_override("separation", 6)
	header.add_child(font_box)
	var font_label = UiTheme.make_label("Шрифт:", 14, UiTheme.MUTED, false)
	font_label.tooltip_text = "Масштаб всех шрифтов приложения (80–160%)."
	font_box.add_child(font_label)
	_font_slider = HSlider.new()
	_font_slider.min_value = FONT_SCALE_MIN
	_font_slider.max_value = FONT_SCALE_MAX
	_font_slider.step = 5
	_font_slider.value = float(_font_scale_percent)
	_font_slider.custom_minimum_size = Vector2(110, 0)
	_font_slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_font_slider.tooltip_text = "Размер всех шрифтов приложения: от 80% до 160%. Настройка сохраняется между запусками."
	_font_slider.value_changed.connect(_on_font_scale_changed)
	font_box.add_child(_font_slider)
	_font_value_label = UiTheme.make_label("%d%%" % _font_scale_percent, 14, UiTheme.MUTED, false)
	_font_value_label.custom_minimum_size = Vector2(44, 0)
	_font_value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	font_box.add_child(_font_value_label)

	flat_toggle = CheckButton.new()
	flat_toggle.text = "Бемольные обозначения (Db вместо C#)"
	flat_toggle.tooltip_text = "Меняет только подписи нот: расчёт идёт по тем же 12 нотам. Например, C# будет показан как Db."
	flat_toggle.button_pressed = state.flat_display
	flat_toggle.toggled.connect(_on_flat_toggled)
	header.add_child(flat_toggle)

	header_info = UiTheme.make_label("", 15, UiTheme.CHORD, true)
	root_box.add_child(header_info)

	var octave_row = HBoxContainer.new()
	octave_row.add_theme_constant_override("separation", 8)
	root_box.add_child(octave_row)
	octave_row.add_child(HelpLink.make_link_button("Октава аккордов:", 14, UiTheme.MUTED, "notes_octaves", state, "Справка: ноты и октавы"))
	_chord_octave_opt = _make_octave_option()
	_chord_octave_opt.tooltip_text = "Октава аккордов на вкладке «Нота и аккорд» и в редакторе фразы. Корень аккорда берётся в этой октаве, остальные ноты строятся вверх. 4 = C4–B4 (по умолчанию)."
	_chord_octave_opt.item_selected.connect(_on_chord_octave_selected)
	octave_row.add_child(_chord_octave_opt)
	octave_row.add_child(HelpLink.make_link_button("Октава мелодии:", 14, UiTheme.MUTED, "notes_octaves", state, "Справка: ноты и октавы"))
	_melody_octave_opt = _make_octave_option()
	_melody_octave_opt.tooltip_text = "Октава мелодии в редакторе фразы и одиночной ноты на вкладке «Нота и аккорд». 4 = C4–B4 (по умолчанию)."
	_melody_octave_opt.item_selected.connect(_on_melody_octave_selected)
	octave_row.add_child(_melody_octave_opt)
	var octave_hint = UiTheme.make_label("Аккорд — вверх от корня. В октаве 5 ноты выше B5 звучат со сдвигом ×2 (короче).", 13, UiTheme.MUTED)
	octave_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	octave_hint.tooltip_text = "Октава 4 — C4–B4 без сдвига сэмплов. Октава 5 использует сдвиг ×2 только для нот выше B5: они звучат выше, но короче примерно вдвое."
	octave_row.add_child(octave_hint)

	tabs = TabContainer.new()
	tabs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_box.add_child(tabs)

	_add_tab(MaterialTab.new(), "Нота и аккорд")
	_add_tab(ModesTab.new(), "Гаммы и лады")
	_add_tab(DegreesTab.new(), "Ступени")
	_add_tab(PhraseTab.new(), "Редактор фразы")
	_add_tab(GuitarTab.new(), "Табулатура")
	_add_tab(HelpTab.new(), "Справка")
	_help_tab_index = tab_list.size() - 1
	_help_tab = tab_list[_help_tab_index]
	_help_tab.back_requested.connect(_on_help_back_requested)
	tabs.tab_changed.connect(_on_tab_changed)

func _add_tab(tab, title: String) -> void:
	tab.state = state
	tab.audio = audio
	tabs.add_child(tab)
	var index = tabs.get_tab_count() - 1
	tabs.set_tab_title(index, title)
	tab_list.append(tab)

func _load_font_scale() -> int:
	var config = ConfigFile.new()
	if config.load(SETTINGS_PATH) != OK:
		return FONT_SCALE_DEFAULT
	var saved = int(config.get_value("ui", "font_scale_percent", FONT_SCALE_DEFAULT))
	return clampi(saved, FONT_SCALE_MIN, FONT_SCALE_MAX)

func _save_font_scale(percent: int) -> void:
	var config = ConfigFile.new()
	config.load(SETTINGS_PATH)
	config.set_value("ui", "font_scale_percent", percent)
	config.save(SETTINGS_PATH)

func _on_font_scale_changed(value: float) -> void:
	var percent = clampi(int(round(value)), FONT_SCALE_MIN, FONT_SCALE_MAX)
	if percent == _font_scale_percent:
		return
	_font_scale_percent = percent
	if _font_value_label != null:
		_font_value_label.text = "%d%%" % percent
	UiTheme.apply_font_scale(self, theme, float(percent) / 100.0)
	_save_font_scale(percent)
	if not _refresh_queued:
		_refresh_queued = true
		call_deferred("_refresh_all_tabs")

func _refresh_header() -> void:
	var chord = MusicData.chord_by_id(state.chord_id)
	header_info.text = "Сейчас: %s · аккорд %s (%s) · лад: %s" % [
		Theory.note_label(state.root_pc, state.flat_display),
		Theory.chord_symbol(state.root_pc, state.chord_id, state.flat_display),
		str(chord["name"]).to_lower(),
		Theory.mode_label(state.root_pc, state.mode_id, state.flat_display)
	]

func _make_octave_option() -> OptionButton:
	var option = OptionButton.new()
	option.custom_minimum_size = Vector2(64, 0)
	for value in range(Theory.MIN_OCTAVE, Theory.MAX_OCTAVE + 1):
		option.add_item(str(value))
		option.set_item_metadata(option.item_count - 1, value)
	return option

func _select_octave(option: OptionButton, octave: int) -> void:
	option.set_block_signals(true)
	for i in range(option.item_count):
		if int(option.get_item_metadata(i)) == octave:
			option.select(i)
			break
	option.set_block_signals(false)

func _sync_octave_controls() -> void:
	if _chord_octave_opt == null or _melody_octave_opt == null:
		return
	_select_octave(_chord_octave_opt, int(state.chord_octave))
	_select_octave(_melody_octave_opt, int(state.melody_octave))

func _on_chord_octave_selected(index: int) -> void:
	state.set_chord_octave(int(_chord_octave_opt.get_item_metadata(index)))

func _on_melody_octave_selected(index: int) -> void:
	state.set_melody_octave(int(_melody_octave_opt.get_item_metadata(index)))

func _on_flat_toggled(pressed: bool) -> void:
	if _syncing_header:
		return
	state.set_flat(pressed)

func _on_state_changed(_what: String) -> void:
	_syncing_header = true
	flat_toggle.button_pressed = state.flat_display
	_syncing_header = false
	_sync_octave_controls()
	_refresh_header()
	# Перерисовываем вкладки отложенно, чтобы не менять содержимое списка
	# внутри его же сигнала item_selected.
	if not _refresh_queued:
		_refresh_queued = true
		call_deferred("_refresh_all_tabs")

func _on_tab_changed(tab_index: int) -> void:
	if tab_index < 0 or tab_index >= tab_list.size():
		return
	if tab_index != _help_tab_index and _help_tab != null:
		_help_return_tab = -1
		_help_tab.set_return_tab(-1)
	var tab = tab_list[tab_index]
	if tab.has_method("refresh"):
		tab.refresh()

func _on_help_requested(article_id: String) -> void:
	if _help_tab == null:
		return
	if tabs.current_tab != _help_tab_index:
		_help_return_tab = tabs.current_tab
		tabs.current_tab = _help_tab_index
	_help_tab.set_return_tab(_help_return_tab)
	_help_tab.open_article(article_id)

func _on_help_back_requested() -> void:
	if _help_return_tab < 0 or _help_return_tab >= tab_list.size() or _help_return_tab == _help_tab_index:
		return
	var target_tab = _help_return_tab
	_help_return_tab = -1
	_help_tab.set_return_tab(-1)
	tabs.current_tab = target_tab

func _refresh_all_tabs() -> void:
	_refresh_queued = false
	for tab in tab_list:
		if tab.has_method("refresh"):
			tab.refresh()
