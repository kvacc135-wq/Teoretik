extends ScrollContainer

const UiTheme = preload("res://scripts/ui/ui_theme.gd")
const Theory = preload("res://scripts/music/theory.gd")
const Guitar = preload("res://scripts/music/guitar.gd")
const GuitarSampleBank = preload("res://scripts/audio/guitar_sample_bank.gd")
const TabView = preload("res://scripts/ui/guitar_tab_view.gd")
const HelpLink = preload("res://scripts/ui/help_link.gd")
const GlossaryText = preload("res://scripts/ui/glossary_text.gd")
const Loc = preload("res://scripts/i18n/loc.gd")

const STEPS_PER_SYSTEM := 10

var state = null
var audio = null

var _blocks_box: VBoxContainer = null
var _message_label: Label = null
var _status_label: Label = null
var _play_btn: Button = null
var _stop_btn: Button = null
var _loop_toggle: CheckBox = null
var _playback_steps: Array = []
var _has_playable: bool = false
var _tab_playing: bool = false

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

	content.add_child(HelpLink.make_link_button(Loc.t("Табулатура для гитары", "Guitar Tablature"), 22, UiTheme.TEXT, "guitar_tab", state, Loc.t("Справка: гитара и табулатура", "Help: guitar and tablature")))
	content.add_child(_make_body(Loc.t("Здесь фраза из редактора показана для стандартного строя E–A–D–G–B–E без каподастра. Верхняя линия — 1-я струна (высокая e), нижняя — 6-я (низкая E). Цифра — [[guitar_tab|лад]], 0 — открытая струна, × — струна не играет, «—» — шаг без аккорда или пауза. Каждый столбец — шаг фразы; шаги идут слева направо и при необходимости переносятся на следующую строку. Подробнее: [[guitar_shapes|гитарные аппликатуры]] · [[guitar_melody|мелодия на грифе]] · [[notes_octaves|ноты и октавы]].", "Here the phrase from the editor is shown for standard tuning E–A–D–G–B–E with no capo. The top line is string 1 (high e), the bottom line is string 6 (low E). A number is a [[guitar_tab|fret]], 0 is an open string, × means the string does not sound, and “—” is a step without a chord or a rest. Each column is one phrase step; steps run left to right and wrap to the next system when needed. More: [[guitar_shapes|guitar shapes]] · [[guitar_melody|melody on the fretboard]] · [[notes_octaves|notes and octaves]]."), 15, UiTheme.MUTED))

	var toolbar = HBoxContainer.new()
	toolbar.add_theme_constant_override("separation", 8)
	content.add_child(toolbar)
	_play_btn = Button.new()
	_play_btn.text = Loc.t("▶ Прослушать", "▶ Play")
	_play_btn.tooltip_text = Loc.t("Проиграть табулатуру гитарными сэмплами (440 Гц): аккорд и мелодия каждого шага звучат вместе, шаги сменяются каждые 2.5 с. В каждом шаге звучат ровно те струны и лады, что показаны в столбцах.", "Play the tablature with guitar samples (440 Hz): each step's chord and melody sound together, and steps change every 2.5 s. Each step sounds exactly the strings and frets shown in its column.")
	_play_btn.pressed.connect(_on_play_pressed)
	toolbar.add_child(_play_btn)
	_stop_btn = Button.new()
	_stop_btn.text = Loc.t("■ Стоп", "■ Stop")
	_stop_btn.tooltip_text = Loc.t("Остановить проигрывание табулатуры, включая финальный хвост.", "Stop tablature playback, including the final tail.")
	_stop_btn.pressed.connect(_on_stop_pressed)
	toolbar.add_child(_stop_btn)
	_loop_toggle = CheckBox.new()
	_loop_toggle.text = Loc.t("Повторять", "Loop")
	_loop_toggle.button_pressed = true
	_loop_toggle.tooltip_text = Loc.t("Выключено: один проход, последний шаг дозвучивает до конца. Включено: после последнего шага звук затухает и табулатура повторяется по кругу.", "Off: one pass, the last step rings out to the end. On: after the last step the sound fades out and the tablature repeats.")
	_loop_toggle.toggled.connect(_on_loop_toggled)
	toolbar.add_child(_loop_toggle)
	if audio != null:
		audio.playback_finished.connect(_on_audio_finished)
	_play_btn.disabled = true
	_stop_btn.disabled = audio == null

	_status_label = UiTheme.make_label("", 14, UiTheme.MUTED)
	content.add_child(_status_label)

	_message_label = UiTheme.make_label("", 15, UiTheme.TEXT)
	_message_label.visible = false
	content.add_child(_message_label)

	_blocks_box = VBoxContainer.new()
	_blocks_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_blocks_box.add_theme_constant_override("separation", 16)
	content.add_child(_blocks_box)

	content.add_child(_make_body(Loc.t("[[guitar_shapes|Аппликатуры]] — стандартные гитарные формы для стандартного строя. Звук табулатуры — всегда записанные гитарные сэмплы (440 Гц), ровно по показанным струнам и ладам; переключатель «Звук» в шапке на неё не влияет. Октавы, [[inversions|обращения]] и галочка «Аккорды в одной октаве» из других вкладок тоже не влияют. Мелодия берётся в октаве мелодии из шапки; если нота не помещается в первые 12 ладов (выше E5), шаг помечается предупреждением. Подробнее: [[guitar_shapes|формы и обращения]] · [[voicings_register|регистр]] · [[capo_transpose|каподастр и транспонирование]].", "[[guitar_shapes|Chord shapes]] are standard guitar shapes for standard tuning. Tablature playback always uses the recorded guitar samples (440 Hz), exactly on the strings and frets shown; the “Sound” selector in the header does not affect it. Octaves, [[inversions|inversions]] and the “Chords in one octave” checkbox from other tabs do not affect it either. The melody uses the melody octave from the header; if a note does not fit within the first 12 frets (above E5), the step is marked with a warning. More: [[guitar_shapes|shapes and inversions]] · [[voicings_register|register]] · [[capo_transpose|capo and transposition]]."), 13, UiTheme.MUTED))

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
	block.add_child(HelpLink.make_link_button(title, 18, UiTheme.TEXT, help_id, state, Loc.t("Открыть справку", "Open help")))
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

func _set_status(text: String, color: Color = Color(0.604, 0.651, 0.722)) -> void:
	if _status_label == null:
		return
	_status_label.text = text
	_status_label.add_theme_color_override("font_color", color)

func _update_playback_controls() -> void:
	if _play_btn == null:
		return
	_play_btn.disabled = audio == null or not _has_playable
	_stop_btn.disabled = audio == null

func refresh() -> void:
	if _blocks_box == null or state == null:
		return
	if _tab_playing:
		if audio != null:
			audio.stop()
		_tab_playing = false
		_set_status(Loc.t("Остановлено.", "Stopped."))
	_playback_steps = []
	_has_playable = false
	UiTheme.clear_children(_blocks_box)
	_message_label.text = ""
	_message_label.visible = false
	_set_status("")
	if not state.phrase.has_content():
		_message_label.text = Loc.t("Фраза пуста. Добавьте аккорды или ноты в редакторе фразы — табулатура появится здесь.", "The phrase is empty. Add chords or notes in the Phrase Editor and the tablature will appear here.")
		_message_label.visible = true
		_update_playback_controls()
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
		var chord_notes = []
		var melody_note = {}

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
				for s in range(6):
					var shape_fret = int(shape[s])
					if shape_fret >= 0 and shape_fret <= GuitarSampleBank.MAX_FRET:
						chord_notes.append({"string_index": s, "fret": shape_fret})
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
				unplayable_steps.append(Loc.t("шаг {n} ({note})", "step {n} ({note})", {"n": i + 1, "note": note_label}))
				melody_columns.append({"step": i + 1, "top_label": "—", "cells": [-2, -2, -2, -2, -2, -2], "tone": "melody"})
			else:
				var note_cells = [-2, -2, -2, -2, -2, -2]
				var melody_string = int(pos["string"])
				var melody_fret = int(pos["fret"])
				note_cells[melody_string - 1] = melody_fret
				melody_columns.append({"step": i + 1, "top_label": note_label, "cells": note_cells, "tone": "melody"})
				if melody_fret >= 0 and melody_fret <= GuitarSampleBank.MAX_FRET:
					melody_note = {"string_index": 6 - melody_string, "fret": melody_fret}

		_playback_steps.append({"chord_notes": chord_notes, "melody_note": melody_note})
		if not chord_notes.is_empty() or not melody_note.is_empty():
			_has_playable = true

	_add_block(Loc.t("Аккорды", "Chords"), Loc.t("Столбцы — шаги фразы. Аппликатура — вертикальный срез: сверху 1-я струна, снизу 6-я; × — струна не играет, 0 — открытая.", "Columns are phrase steps. Each shape is a vertical slice: string 1 on top, string 6 at the bottom; × means the string does not sound, 0 is open."), chord_columns, has_chords, Loc.t("Аккорды не добавлены.", "No chords added."), "guitar_shapes")
	_add_block(Loc.t("Мелодия", "Melody"), Loc.t("Одна нота на шаг; струна и лад выбраны с минимальным ладом в пределах 0–12. «—» — пауза.", "One note per step; the string and fret are chosen with the lowest fret within 0–12. “—” is a rest."), melody_columns, has_melody, Loc.t("Мелодия не добавлена.", "No melody added."), "guitar_melody")

	if not missing_shape_steps.is_empty():
		_add_warning(Loc.t("Для шагов {steps} нет гитарной аппликатуры в первой версии (поддерживаются трезвучия major/minor/dim).", "There is no guitar shape for steps {steps} in this first version (major/minor/dim triads are supported).", {"steps": _format_steps(missing_shape_steps)}))
	if not unplayable_steps.is_empty():
		_add_warning(Loc.t("Не удалось показать на первых 12 ладах: {steps}. Ноты выше E5 (1-я струна, 12-й лад) в этом диапазоне не сыграть — выберите октаву мелодии ниже или транспонируйте фразу.", "Could not show within the first 12 frets: {steps}. Notes above E5 (string 1, fret 12) cannot be played in this range — choose a lower melody octave or transpose the phrase.", {"steps": ", ".join(unplayable_steps)}))
	if not _has_playable:
		_set_status(Loc.t("В табулатуре нет нот для проигрывания.", "The tablature has no notes to play."), UiTheme.TENSION)

	_update_playback_controls()

func _on_play_pressed() -> void:
	if audio == null:
		return
	if not _has_playable or _playback_steps.is_empty():
		_set_status(Loc.t("В табулатуре нет нот для проигрывания.", "The tablature has no notes to play."), UiTheme.TENSION)
		return
	audio.play_tab_steps(_playback_steps, _loop_toggle.button_pressed)
	_tab_playing = true
	_set_status(Loc.t("Звучит табулатура: гитарные сэмплы (440 Гц), шагов {steps}. Шаги сменяются каждые 2.5 с.", "Playing tablature: guitar samples (440 Hz), {steps} steps. Steps change every 2.5 s.", {"steps": _playback_steps.size()}))

func _on_stop_pressed() -> void:
	if audio != null:
		audio.stop()
	_tab_playing = false
	_set_status(Loc.t("Остановлено.", "Stopped."))

func _on_loop_toggled(enabled: bool) -> void:
	if audio != null:
		audio.set_loop(enabled)

func _on_audio_finished() -> void:
	if not _tab_playing:
		return
	_tab_playing = false
	_set_status(Loc.t("Прослушивание завершено.", "Playback finished."))
