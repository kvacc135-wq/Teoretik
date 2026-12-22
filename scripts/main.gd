extends Control

const UiTheme = preload("res://scripts/ui/ui_theme.gd")
const AppState = preload("res://scripts/app_state.gd")
const AudioService = preload("res://scripts/audio/audio_service.gd")
const MaterialTab = preload("res://scripts/ui/material_tab.gd")
const ModesTab = preload("res://scripts/ui/modes_tab.gd")
const DegreesTab = preload("res://scripts/ui/degrees_tab.gd")
const PhraseTab = preload("res://scripts/ui/phrase_tab.gd")
const GuitarTab = preload("res://scripts/ui/guitar_tab.gd")
const MusicData = preload("res://scripts/music/music_data.gd")
const Theory = preload("res://scripts/music/theory.gd")

var state = null
var audio = null
var tabs: TabContainer = null
var header_info: Label = null
var flat_toggle: CheckButton = null
var _chord_octave_opt: OptionButton = null
var _melody_octave_opt: OptionButton = null
var tab_list: Array = []
var _syncing_header = false
var _refresh_queued = false

func _ready() -> void:
	get_window().min_size = Vector2i(1024, 700)
	theme = UiTheme.make_theme()
	state = AppState.new()
	audio = AudioService.new()
	add_child(audio)
	_build_ui()
	_sync_octave_controls()
	state.changed.connect(_on_state_changed)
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
	octave_row.add_child(UiTheme.make_label("Октава аккордов:", 14, UiTheme.MUTED, false))
	_chord_octave_opt = _make_octave_option()
	_chord_octave_opt.tooltip_text = "Октава аккордов на вкладке «Нота и аккорд» и в редакторе фразы. Корень аккорда берётся в этой октаве, остальные ноты строятся вверх. 4 = C4–B4 (по умолчанию)."
	_chord_octave_opt.item_selected.connect(_on_chord_octave_selected)
	octave_row.add_child(_chord_octave_opt)
	octave_row.add_child(UiTheme.make_label("Октава мелодии:", 14, UiTheme.MUTED, false))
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
	tabs.tab_changed.connect(_on_tab_changed)

func _add_tab(tab, title: String) -> void:
	tab.state = state
	tab.audio = audio
	tabs.add_child(tab)
	var index = tabs.get_tab_count() - 1
	tabs.set_tab_title(index, title)
	tab_list.append(tab)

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
	var tab = tab_list[tab_index]
	if tab.has_method("refresh"):
		tab.refresh()

func _refresh_all_tabs() -> void:
	_refresh_queued = false
	for tab in tab_list:
		if tab.has_method("refresh"):
			tab.refresh()
