extends ScrollContainer

const UiTheme = preload("res://scripts/ui/ui_theme.gd")
const MusicData = preload("res://scripts/music/music_data.gd")
const Theory = preload("res://scripts/music/theory.gd")

var state = null
var audio = null

var _root_buttons: Array = []
var _chord_option: OptionButton = null
var _chord_desc: Label = null
var _chord_title: Label = null
var _notes_flow: HFlowContainer = null
var _play_note_btn: Button = null
var _play_chord_btn: Button = null

func _ready() -> void:
	horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	_build()
	refresh()

func _build() -> void:
	var content = VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 10)
	add_child(content)

	content.add_child(UiTheme.make_label("Нота и аккорд", 22, UiTheme.TEXT, false))
	content.add_child(UiTheme.make_label("Выберите основную ноту (тонику) и тип аккорда. Приложение покажет ноты аккорда и поможет подобрать лады. Все рекомендации — подсказки, а не единственно верные правила.", 15, UiTheme.MUTED))

	# Основная нота.
	var root_panel = UiTheme.make_panel(UiTheme.PANEL, 14, 12, 8)
	content.add_child(root_panel)
	var root_box = VBoxContainer.new()
	root_box.add_theme_constant_override("separation", 8)
	root_panel.add_child(root_box)
	var root_title = UiTheme.make_label("1. Основная нота (тоника)", 17, UiTheme.TEXT, false)
	root_title.tooltip_text = "Тоника — главная нота: относительно неё мы слушаем лад и строим аккорд. Она задаёт «точку отсчёта»."
	root_box.add_child(root_title)
	var root_grid = GridContainer.new()
	root_grid.columns = 6
	root_grid.add_theme_constant_override("h_separation", 6)
	root_grid.add_theme_constant_override("v_separation", 6)
	root_box.add_child(root_grid)
	var group = ButtonGroup.new()
	for pc in range(12):
		var btn = Button.new()
		btn.toggle_mode = true
		btn.button_group = group
		btn.custom_minimum_size = Vector2(118, 38)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.tooltip_text = "Выбрать эту ноту как основную (тонику)"
		btn.pressed.connect(_on_root_pressed.bind(pc))
		root_grid.add_child(btn)
		_root_buttons.append(btn)

	# Тип аккорда.
	var chord_panel = UiTheme.make_panel(UiTheme.PANEL, 14, 12, 8)
	content.add_child(chord_panel)
	var chord_box = VBoxContainer.new()
	chord_box.add_theme_constant_override("separation", 8)
	chord_panel.add_child(chord_box)
	var chord_title = UiTheme.make_label("2. Тип аккорда", 17, UiTheme.TEXT, false)
	chord_title.tooltip_text = "Аккорд — несколько нот, звучащих вместе. Его тип задаёт интервалы от основной ноты."
	chord_box.add_child(chord_title)
	_chord_option = OptionButton.new()
	_chord_option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_chord_option.tooltip_text = "Выберите тип аккорда: мажорный, минорный, уменьшённый, увеличенный, sus2, sus4 или септаккорд."
	for chord in MusicData.CHORD_TYPES:
		_chord_option.add_item(str(chord["name"]))
		_chord_option.set_item_metadata(_chord_option.item_count - 1, str(chord["id"]))
	_chord_option.item_selected.connect(_on_chord_selected)
	chord_box.add_child(_chord_option)
	_chord_desc = UiTheme.make_label("", 14, UiTheme.MUTED)
	chord_box.add_child(_chord_desc)

	# Результат.
	var result_panel = UiTheme.make_panel(UiTheme.PANEL_ALT, 14, 12, 8)
	content.add_child(result_panel)
	var result_box = VBoxContainer.new()
	result_box.add_theme_constant_override("separation", 8)
	result_panel.add_child(result_box)
	_chord_title = UiTheme.make_label("", 20, UiTheme.CHORD)
	result_box.add_child(_chord_title)
	var notes_title = UiTheme.make_label("Ноты аккорда:", 15, UiTheme.TEXT, false)
	result_box.add_child(notes_title)
	_notes_flow = HFlowContainer.new()
	_notes_flow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_notes_flow.add_theme_constant_override("h_separation", 8)
	_notes_flow.add_theme_constant_override("v_separation", 8)
	result_box.add_child(_notes_flow)
	result_box.add_child(UiTheme.make_label("Обозначения: b — бемоль, # — диез.", 13, UiTheme.MUTED))

	if audio != null:
		var buttons = HBoxContainer.new()
		buttons.add_theme_constant_override("separation", 8)
		result_box.add_child(buttons)
		_play_note_btn = Button.new()
		_play_note_btn.text = "▶ Нота"
		_play_note_btn.tooltip_text = "Прослушать выбранную основную ноту простым электронным тоном."
		_play_note_btn.pressed.connect(_on_play_note)
		buttons.add_child(_play_note_btn)
		_play_chord_btn = Button.new()
		_play_chord_btn.text = "▶ Аккорд"
		_play_chord_btn.tooltip_text = "Прослушать выбранный аккорд."
		_play_chord_btn.pressed.connect(_on_play_chord)
		buttons.add_child(_play_chord_btn)

func refresh() -> void:
	if _chord_title == null or state == null:
		return
	var flat = bool(state.flat_display)
	for pc in range(12):
		var btn = _root_buttons[pc]
		btn.text = Theory.note_label(pc, flat)
		btn.set_pressed_no_signal(pc == int(state.root_pc))

	for i in range(_chord_option.item_count):
		if str(_chord_option.get_item_metadata(i)) == str(state.chord_id):
			_chord_option.select(i)
			break

	var chord = MusicData.chord_by_id(state.chord_id)
	_chord_desc.text = "Что это: " + str(chord["desc"])
	var symbol = Theory.chord_symbol(int(state.root_pc), str(state.chord_id), flat)
	_chord_title.text = "Аккорд %s: %s, %s" % [
		symbol,
		Theory.note_label(int(state.root_pc), flat),
		str(chord["name"]).to_lower()
	]

	UiTheme.clear_children(_notes_flow)
	for pc in Theory.chord_pcs(int(state.root_pc), str(state.chord_id)):
		var chip = UiTheme.make_chip("● " + Theory.note_label(int(pc), flat), UiTheme.CHORD_BG, UiTheme.CHORD_FG)
		chip.tooltip_text = "Нота входит в выбранный аккорд"
		_notes_flow.add_child(chip)

func _on_root_pressed(pc: int) -> void:
	state.set_root(pc)

func _on_chord_selected(index: int) -> void:
	var id = str(_chord_option.get_item_metadata(index))
	state.set_chord(id)

func _chord_midis() -> Array:
	var root = int(state.root_pc)
	var result = []
	for iv in Theory.pcs_to_intervals(root, Theory.chord_pcs(root, str(state.chord_id))):
		result.append(48 + root + int(iv))
	return result

func _on_play_note() -> void:
	if audio != null:
		audio.play_note(60 + int(state.root_pc))

func _on_play_chord() -> void:
	if audio != null:
		audio.play_chord(_chord_midis())
