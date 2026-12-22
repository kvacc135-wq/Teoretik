extends Control

const UiTheme = preload("res://scripts/ui/ui_theme.gd")
const AppState = preload("res://scripts/app_state.gd")
const AudioService = preload("res://scripts/audio/audio_service.gd")
const MaterialTab = preload("res://scripts/ui/material_tab.gd")
const ModesTab = preload("res://scripts/ui/modes_tab.gd")
const DegreesTab = preload("res://scripts/ui/degrees_tab.gd")
const PhraseTab = preload("res://scripts/ui/phrase_tab.gd")
const MusicData = preload("res://scripts/music/music_data.gd")
const Theory = preload("res://scripts/music/theory.gd")

var state = null
var audio = null
var tabs: TabContainer = null
var header_info: Label = null
var flat_toggle: CheckButton = null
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

	tabs = TabContainer.new()
	tabs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_box.add_child(tabs)

	_add_tab(MaterialTab.new(), "Нота и аккорд")
	_add_tab(ModesTab.new(), "Гаммы и лады")
	_add_tab(DegreesTab.new(), "Ступени")
	_add_tab(PhraseTab.new(), "Редактор фразы")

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

func _on_flat_toggled(pressed: bool) -> void:
	if _syncing_header:
		return
	state.set_flat(pressed)

func _on_state_changed(_what: String) -> void:
	_syncing_header = true
	flat_toggle.button_pressed = state.flat_display
	_syncing_header = false
	_refresh_header()
	# Перерисовываем вкладки отложенно, чтобы не менять содержимое списка
	# внутри его же сигнала item_selected.
	if not _refresh_queued:
		_refresh_queued = true
		call_deferred("_refresh_all_tabs")

func _refresh_all_tabs() -> void:
	_refresh_queued = false
	for tab in tab_list:
		if tab.has_method("refresh"):
			tab.refresh()
