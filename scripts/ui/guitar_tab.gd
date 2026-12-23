extends ScrollContainer

const UiTheme = preload("res://scripts/ui/ui_theme.gd")
const Theory = preload("res://scripts/music/theory.gd")
const Guitar = preload("res://scripts/music/guitar.gd")
const TabView = preload("res://scripts/ui/guitar_tab_view.gd")
const HelpLink = preload("res://scripts/ui/help_link.gd")
const GlossaryText = preload("res://scripts/ui/glossary_text.gd")

const STEPS_PER_SYSTEM := 10

var state = null
var audio = null

var _blocks_box: VBoxContainer = null
var _message_label: Label = null

func _make_body(markup: String, base_size: int = 14, base_color: Color = Color(0.910, 0.925, 0.953)) -> GlossaryText:
	var body = GlossaryText.new()
	body.setup(markup, base_size, base_color, Callable(state, "request_help"))
	return body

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

	content.add_child(HelpLink.make_link_button("Табулатура для гитары", 22, UiTheme.TEXT, "guitar_tab", state, "Справка: гитара и табулатура"))
	content.add_child(_make_body("Здесь фраза из редактора показана для стандартного строя E–A–D–G–B–E без каподастра. Верхняя линия — 1-я струна (высокая e), нижняя — 6-я (низкая E). Цифра — [[guitar_tab|лад]], 0 — открытая струна, × — струна не играет, «—» — шаг без аккорда или пауза. Каждый столбец — шаг фразы; шаги идут слева направо и при необходимости переносятся на следующую строку. Подробнее: [[guitar_shapes|гитарные аппликатуры]] · [[guitar_melody|мелодия на грифе]] · [[notes_octaves|ноты и октавы]].", 15, UiTheme.MUTED))

	_message_label = UiTheme.make_label("", 15, UiTheme.TEXT)
	_message_label.visible = false
	content.add_child(_message_label)

	_blocks_box = VBoxContainer.new()
	_blocks_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_blocks_box.add_theme_constant_override("separation", 16)
	content.add_child(_blocks_box)

	content.add_child(_make_body("[[guitar_shapes|Аппликатуры]] — стандартные гитарные формы для стандартного строя. Октавы, [[inversions|обращения]] и галочка «Аккорды в одной октаве» из других вкладок на табулатуру не влияют. Мелодия берётся в октаве мелодии из шапки; если нота не помещается в первые 20 ладов, шаг помечается предупреждением. Подробнее: [[guitar_shapes|формы и обращения]] · [[voicings_register|регистр]] · [[capo_transpose|каподастр и транспонирование]].", 13, UiTheme.MUTED))

func _format_steps(values: Array) -> String:
	var parts = []
	for value in values:
		parts.append(str(value))
	return ", ".join(parts)

func _add_warning(text: String) -> void:
	var panel = UiTheme.make_panel(UiTheme.TENSION_BG, 12, 8, 8)
	var label = UiTheme.make_label(text, 14, UiTheme.TENSION_FG)
	panel.add_child(label)
	_blocks_box.add_child(panel)

func _steps_per_system() -> int:
	var factor = clampf(UiTheme.font_scale, 1.0, 3.0)
	return maxi(4, int(floor(float(STEPS_PER_SYSTEM) / factor)))

func _add_block(title: String, subtitle: String, columns: Array, has_any: bool, empty_text: String, help_id: String) -> void:
	var block = VBoxContainer.new()
	block.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	block.add_theme_constant_override("separation", 6)
	_blocks_box.add_child(block)
	block.add_child(HelpLink.make_link_button(title, 18, UiTheme.TEXT, help_id, state, "Открыть справку"))
	block.add_child(UiTheme.make_label(subtitle, 13, UiTheme.MUTED))
	if not has_any:
		block.add_child(UiTheme.make_label(empty_text, 14, UiTheme.MUTED))
		return
	var chunk_size = _steps_per_system()
	var start = 0
	while start < columns.size():
		var end = mini(start + chunk_size, columns.size())
		var view = TabView.new()
		view.set_columns(columns.slice(start, end))
		block.add_child(view)
		start = end

func refresh() -> void:
	if _blocks_box == null or state == null:
		return
	UiTheme.clear_children(_blocks_box)
	_message_label.text = ""
	_message_label.visible = false
	if not state.phrase.has_content():
		_message_label.text = "Фраза пуста. Добавьте аккорды или ноты в редакторе фразы — табулатура появится здесь."
		_message_label.visible = true
		return

	var flat = bool(state.flat_display)
	var tonic = int(state.root_pc)
	var mode_id = str(state.mode_id)
	var step_count = state.phrase.steps.size()
	var chord_columns = []
	var melody_columns = []
	var has_chords = false
	var has_melody = false
	var unplayable_steps = []
	var missing_shape_steps = []

	for i in range(step_count):
		var degree = state.phrase.get_chord_degree(i)
		if degree < 0:
			chord_columns.append({"step": i + 1, "top_label": "—", "cells": [-2, -2, -2, -2, -2, -2], "tone": "chord"})
		else:
			has_chords = true
			var triad = Theory.degree_triad(tonic, mode_id, degree)
			var quality = str(triad["type"]["id"])
			var shape = Guitar.fingering(int(triad["root_pc"]), quality)
			var chord_label = Theory.chord_symbol_from_type(int(triad["root_pc"]), triad["type"], flat)
			if shape.size() == 6:
				var chord_cells = [int(shape[5]), int(shape[4]), int(shape[3]), int(shape[2]), int(shape[1]), int(shape[0])]
				chord_columns.append({"step": i + 1, "top_label": chord_label, "cells": chord_cells, "tone": "chord"})
			else:
				missing_shape_steps.append(i + 1)
				chord_columns.append({"step": i + 1, "top_label": chord_label, "cells": [-2, -2, -2, -2, -2, -2], "tone": "chord"})

		var pc = state.phrase.get_melody(i)
		if pc < 0:
			melody_columns.append({"step": i + 1, "top_label": "—", "cells": [-2, -2, -2, -2, -2, -2], "tone": "melody"})
		else:
			has_melody = true
			var midi_value = state.phrase.step_melody_midi(i, tonic, int(state.melody_octave))
			var note_label = Theory.midi_note_label(midi_value, flat)
			var pos = Guitar.melody_position(midi_value)
			if pos.is_empty():
				unplayable_steps.append("шаг %d (%s)" % [i + 1, note_label])
				melody_columns.append({"step": i + 1, "top_label": "—", "cells": [-2, -2, -2, -2, -2, -2], "tone": "melody"})
			else:
				var note_cells = [-2, -2, -2, -2, -2, -2]
				note_cells[int(pos["string"]) - 1] = int(pos["fret"])
				melody_columns.append({"step": i + 1, "top_label": note_label, "cells": note_cells, "tone": "melody"})

	_add_block("Аккорды", "Столбцы — шаги фразы. Аппликатура — вертикальный срез: сверху 1-я струна, снизу 6-я; × — струна не играет, 0 — открытая.", chord_columns, has_chords, "Аккорды не добавлены.", "guitar_shapes")
	_add_block("Мелодия", "Одна нота на шаг; струна и лад выбраны с минимальным ладом. «—» — пауза.", melody_columns, has_melody, "Мелодия не добавлена.", "guitar_melody")

	if not missing_shape_steps.is_empty():
		_add_warning("Для шагов %s нет гитарной аппликатуры в первой версии (поддерживаются трезвучия major/minor/dim)." % _format_steps(missing_shape_steps))
	if not unplayable_steps.is_empty():
		_add_warning("Не удалось показать на первых 20 ладах: %s. Ноты выше C6 (например, при тонике B в октаве мелодии 5) на стандартной гитаре в этом диапазоне не сыграть — выберите октаву мелодии 4 или транспонируйте фразу." % ", ".join(unplayable_steps))
