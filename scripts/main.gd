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
const SettingsTab = preload("res://scripts/ui/settings_tab.gd")
const HelpLink = preload("res://scripts/ui/help_link.gd")
const MusicData = preload("res://scripts/music/music_data.gd")
const Theory = preload("res://scripts/music/theory.gd")
const Loc = preload("res://scripts/i18n/loc.gd")

const SETTINGS_PATH := "user://settings.cfg"
const SOUND_SOURCE_DEFAULT := "bass"

var state = null
var audio = null
var _ui_layer: Control = null
var tabs: TabContainer = null
var header_info: Label = null
var _chord_octave_opt: OptionButton = null
var _melody_octave_opt: OptionButton = null
var _sound_opt: OptionButton = null
var _help_tab = null
var _help_tab_index: int = -1
var _help_return_tab: int = -1
var tab_list: Array = []
var _refresh_queued = false
var _language_rebuild_queued = false

func _ready() -> void:
	var saved = _load_settings()
	state = AppState.new()
	state.language = _valid_language(str(saved.get("language", "en")))
	state.font_scale_percent = clampi(int(saved.get("font_scale_percent", AppState.FONT_SCALE_DEFAULT)), AppState.FONT_SCALE_MIN, AppState.FONT_SCALE_MAX)
	state.sound_source = _valid_sound_source(str(saved.get("sound_source", SOUND_SOURCE_DEFAULT)))
	state.guitar_shape_mode = _valid_shape_mode(str(saved.get("guitar_shape_mode", "auto")))
	state.chord_delay_ms = clampi(int(saved.get("chord_delay_ms", AppState.CHORD_DELAY_DEFAULT)), AppState.CHORD_DELAY_MIN, AppState.CHORD_DELAY_MAX)
	var default_octave = AppState.default_octave_for_source(state.sound_source)
	state.chord_octave = default_octave
	state.melody_octave = default_octave
	Loc.set_language(state.language)
	UiTheme.font_scale = float(state.font_scale_percent) / 100.0
	get_window().min_size = Vector2i(1024, 700)
	theme = UiTheme.make_theme()
	audio = AudioService.new()
	add_child(audio)
	_build_ui()
	_sync_octave_controls()
	_sync_sound_control()
	state.changed.connect(_on_state_changed)
	state.help_requested.connect(_on_help_requested)
	_refresh_header()

func _build_ui() -> void:
	_ui_layer = Control.new()
	_ui_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_ui_layer)
	_ui_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var background = ColorRect.new()
	background.color = UiTheme.BG
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui_layer.add_child(background)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var margin = MarginContainer.new()
	_ui_layer.add_child(margin)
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

	var title = UiTheme.make_label(Loc.t("Теоретик", "Teoretik"), 26, UiTheme.TEXT, false)
	header.add_child(title)
	var subtitle = UiTheme.make_label(Loc.t("тональности, лады и фразы", "keys, modes & phrases"), 14, UiTheme.MUTED, false)
	header.add_child(subtitle)

	var spacer = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(spacer)

	header_info = UiTheme.make_label("", 15, UiTheme.CHORD, true)
	root_box.add_child(header_info)

	var octave_row = HBoxContainer.new()
	octave_row.add_theme_constant_override("separation", 8)
	root_box.add_child(octave_row)
	octave_row.add_child(HelpLink.make_link_button(Loc.t("Октава аккордов:", "Chord octave:"), 14, UiTheme.MUTED, "notes_octaves", state, Loc.t("Справка: ноты и октавы", "Help: notes and octaves")))
	_chord_octave_opt = _make_octave_option()
	_chord_octave_opt.tooltip_text = Loc.t("Октава аккордов на вкладке «Нота и аккорд» и в редакторе фразы. Корень аккорда берётся в этой октаве, остальные ноты строятся вверх. По умолчанию 4 для басс-секвенсора (C4–B4) и 3 для гитары (C3–B3). Действует для басс-секвенсора и гитары; в «Табулатуре» октавы не используются.", "Chord octave on the Note & Chord tab and in the Phrase Editor. The chord root is taken in this octave and the other notes are stacked upward. Defaults to 4 for the bass sequencer (C4–B4) and 3 for the guitar (C3–B3). Applies to both the bass sequencer and the guitar; tablature ignores octave controls.")
	_chord_octave_opt.item_selected.connect(_on_chord_octave_selected)
	octave_row.add_child(_chord_octave_opt)
	octave_row.add_child(HelpLink.make_link_button(Loc.t("Октава мелодии:", "Melody octave:"), 14, UiTheme.MUTED, "notes_octaves", state, Loc.t("Справка: ноты и октавы", "Help: notes and octaves")))
	_melody_octave_opt = _make_octave_option()
	_melody_octave_opt.tooltip_text = Loc.t("Октава мелодии в редакторе фразы и одиночной ноты на вкладке «Нота и аккорд». По умолчанию 4 для басс-секвенсора (C4–B4) и 3 для гитары (C3–B3). Действует для басс-секвенсора и гитары; в «Табулатуре» октавы не используются.", "Melody octave in the Phrase Editor and for the single note on the Note & Chord tab. Defaults to 4 for the bass sequencer (C4–B4) and 3 for the guitar (C3–B3). Applies to both the bass sequencer and the guitar; tablature ignores octave controls.")
	_melody_octave_opt.item_selected.connect(_on_melody_octave_selected)
	octave_row.add_child(_melody_octave_opt)
	var octave_hint = UiTheme.make_label(Loc.t("Октавы — для басс-секвенсора и гитары; в «Табулатуре» звучат ровно её лады.", "Octaves apply to the bass sequencer and guitar; tablature always plays exactly its own frets."), 13, UiTheme.MUTED)
	octave_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	octave_hint.tooltip_text = Loc.t("Басс-секвенсор: октавы 3–5 (ноты выше B5 сдвигаются на октаву вниз с ускорением ×2). Гитара: ноты выше E5 (12-й лад 1-й струны) играются сдвинутым гитарным сэмплом; октава всегда соблюдается.", "Bass sequencer: octaves 3–5 (notes above B5 use a sample one octave lower at ×2 speed). Guitar: notes above E5 (string 1, fret 12) use a shifted guitar sample; the chosen octave is always preserved.")
	octave_row.add_child(octave_hint)

	var sound_row = HBoxContainer.new()
	sound_row.add_theme_constant_override("separation", 8)
	root_box.add_child(sound_row)
	sound_row.add_child(UiTheme.make_label(Loc.t("Звук:", "Sound:"), 14, UiTheme.MUTED, false))
	_sound_opt = OptionButton.new()
	_sound_opt.custom_minimum_size = Vector2(230, 0)
	_sound_opt.add_item(Loc.t("Басс-секвенсор (435 Гц)", "Bass sequencer (435 Hz)"))
	_sound_opt.set_item_metadata(0, "bass")
	_sound_opt.add_item(Loc.t("Гитара (440 Гц)", "Guitar (440 Hz)"))
	_sound_opt.set_item_metadata(1, "guitar")
	_sound_opt.tooltip_text = Loc.t("Источник звука для вкладки «Нота и аккорд» и «Редактор фразы». В «Табулатуре» всегда звучит гитара по записанным струнам и ладам.", "Sound source for the Note & Chord tab and the Phrase Editor. Tablature always uses the guitar with its recorded strings and frets.")
	_sound_opt.item_selected.connect(_on_sound_selected)
	sound_row.add_child(_sound_opt)
	var sound_hint = UiTheme.make_label(Loc.t("Басс-секвенсор настроен на 435 Гц, гитара — на 440 Гц. Октавы применяются к обоим источникам; в «Табулатуре» звук всегда гитарный и соответствует показанным ладам.", "The bass sequencer is tuned to 435 Hz and the guitar to 440 Hz. Octaves apply to both sources; tablature always uses the guitar and matches the frets shown."), 13, UiTheme.MUTED)
	sound_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sound_row.add_child(sound_hint)

	tabs = TabContainer.new()
	tabs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_box.add_child(tabs)

	_add_tab(MaterialTab.new(), Loc.t("Нота и аккорд", "Note & Chord"))
	_add_tab(ModesTab.new(), Loc.t("Гаммы и лады", "Scales & Modes"))
	_add_tab(DegreesTab.new(), Loc.t("Ступени", "Degrees"))
	_add_tab(PhraseTab.new(), Loc.t("Редактор фразы", "Phrase Editor"))
	_add_tab(GuitarTab.new(), Loc.t("Табулатура", "Tablature"))
	_add_tab(HelpTab.new(), Loc.t("Справка", "Help"))
	_help_tab_index = tab_list.size() - 1
	_help_tab = tab_list[_help_tab_index]
	_help_tab.back_requested.connect(_on_help_back_requested)
	_add_tab(SettingsTab.new(), Loc.t("Настройки", "Settings"))
	tabs.tab_changed.connect(_on_tab_changed)

func _add_tab(tab, title: String) -> void:
	tab.state = state
	tab.audio = audio
	tabs.add_child(tab)
	var index = tabs.get_tab_count() - 1
	tabs.set_tab_title(index, title)
	tab_list.append(tab)

func _valid_language(code: String) -> String:
	if code == "ru":
		return "ru"
	return "en"

func _valid_sound_source(code: String) -> String:
	if code == "guitar":
		return "guitar"
	return "bass"

func _valid_shape_mode(code: String) -> String:
	if code == "low" or code == "high":
		return code
	return "auto"

func _load_settings() -> Dictionary:
	var config = ConfigFile.new()
	if config.load(SETTINGS_PATH) != OK:
		return {}
	return {
		"language": str(config.get_value("ui", "language", "en")),
		"font_scale_percent": int(config.get_value("ui", "font_scale_percent", AppState.FONT_SCALE_DEFAULT)),
		"sound_source": str(config.get_value("ui", "sound_source", SOUND_SOURCE_DEFAULT)),
		"guitar_shape_mode": str(config.get_value("ui", "guitar_shape_mode", "auto")),
		"chord_delay_ms": int(config.get_value("ui", "chord_delay_ms", AppState.CHORD_DELAY_DEFAULT))
	}

func _save_setting(key: String, value) -> void:
	var config = ConfigFile.new()
	config.load(SETTINGS_PATH)
	config.set_value("ui", key, value)
	config.save(SETTINGS_PATH)

func _refresh_header() -> void:
	var chord = MusicData.chord_by_id(state.chord_id)
	header_info.text = Loc.t(
		"Сейчас: {note} · аккорд {symbol} ({chord_type}) · лад: {mode}",
		"Now: {note} · chord {symbol} ({chord_type}) · mode: {mode}",
		{
			"note": Theory.note_label(state.root_pc, state.flat_display),
			"symbol": Theory.chord_symbol(state.root_pc, state.chord_id, state.flat_display),
			"chord_type": Loc.field(chord, "name").to_lower(),
			"mode": Theory.mode_label(state.root_pc, state.mode_id, state.flat_display)
		}
	)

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

func _sync_sound_control() -> void:
	if _sound_opt == null or state == null:
		return
	_sound_opt.set_block_signals(true)
	for i in range(_sound_opt.item_count):
		if str(_sound_opt.get_item_metadata(i)) == str(state.sound_source):
			_sound_opt.select(i)
			break
	_sound_opt.set_block_signals(false)

func _on_chord_octave_selected(index: int) -> void:
	state.set_chord_octave(int(_chord_octave_opt.get_item_metadata(index)))

func _on_melody_octave_selected(index: int) -> void:
	state.set_melody_octave(int(_melody_octave_opt.get_item_metadata(index)))

func _on_sound_selected(index: int) -> void:
	var id = str(_sound_opt.get_item_metadata(index))
	if id != "bass" and id != "guitar":
		return
	state.set_sound_source(id)
	_save_setting("sound_source", str(state.sound_source))

func _on_state_changed(what: String) -> void:
	if what == "language":
		_save_setting("language", state.language)
		Loc.set_language(state.language)
		if not _language_rebuild_queued:
			_language_rebuild_queued = true
			call_deferred("_rebuild_ui_for_language")
		return
	if what == "font":
		UiTheme.apply_font_scale(self, theme, float(state.font_scale_percent) / 100.0)
		_save_setting("font_scale_percent", state.font_scale_percent)
		_refresh_header()
		_queue_tabs_refresh()
		return
	if what == "sound":
		_save_setting("sound_source", state.sound_source)
	if what == "guitar_shapes":
		_save_setting("guitar_shape_mode", state.guitar_shape_mode)
		_queue_tabs_refresh()
		return
	if what == "chord_delay":
		_save_setting("chord_delay_ms", state.chord_delay_ms)
		_queue_tabs_refresh()
		return
	_sync_octave_controls()
	_sync_sound_control()
	_refresh_header()
	_queue_tabs_refresh()

func _queue_tabs_refresh() -> void:
	if not _refresh_queued:
		_refresh_queued = true
		call_deferred("_refresh_all_tabs")

func _rebuild_ui_for_language() -> void:
	_language_rebuild_queued = false
	var saved_tab = 0
	if tabs != null:
		saved_tab = tabs.current_tab
	if audio != null:
		audio.stop()
	if _ui_layer != null:
		remove_child(_ui_layer)
		_ui_layer.queue_free()
	_ui_layer = null
	tabs = null
	header_info = null
	_chord_octave_opt = null
	_melody_octave_opt = null
	_sound_opt = null
	_help_tab = null
	_help_tab_index = -1
	_help_return_tab = -1
	tab_list = []
	_refresh_queued = false
	_build_ui()
	_sync_octave_controls()
	_sync_sound_control()
	_refresh_header()
	if tabs != null and tabs.get_tab_count() > 0:
		tabs.current_tab = clampi(saved_tab, 0, tabs.get_tab_count() - 1)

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
