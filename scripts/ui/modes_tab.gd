extends ScrollContainer

const UiTheme = preload("res://scripts/ui/ui_theme.gd")
const MusicData = preload("res://scripts/music/music_data.gd")
const Theory = preload("res://scripts/music/theory.gd")
const Recommendations = preload("res://scripts/music/recommendations.gd")
const HelpLink = preload("res://scripts/ui/help_link.gd")
const GlossaryText = preload("res://scripts/ui/glossary_text.gd")

const MODE_TERMS = {
	"ионийский": "mode_ionian",
	"дорийский": "mode_dorian",
	"фригийский": "mode_phrygian",
	"лидийский": "mode_lydian",
	"миксолидийский": "mode_mixolydian",
	"эолийский": "mode_aeolian",
	"локрийский": "mode_locrian"
}

var state = null
var audio = null

var _info_label: Label = null
var _mode_list: ItemList = null
var _detail_box: VBoxContainer = null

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

	content.add_child(HelpLink.make_link_button("Гаммы и лады", 22, UiTheme.TEXT, "mode_scale_key", state, "Справка: лад, гамма и тональность"))
	content.add_child(_make_body("[[mode_scale_key|Лады]] построены от выбранной ноты. В списке сначала идут те, где есть все ноты аккорда, затем — неполные совпадения. [[mode_scale_key|Тоника + лад = тональность]]: например, до ионийский — это до мажор. Выбор лада — клик в списке; название лада в карточке открывает статью справки.", 15, UiTheme.MUTED))
	_info_label = UiTheme.make_label("", 15, UiTheme.TEXT)
	content.add_child(_info_label)

	var columns = HBoxContainer.new()
	columns.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.add_theme_constant_override("separation", 12)
	content.add_child(columns)

	_mode_list = ItemList.new()
	_mode_list.custom_minimum_size = Vector2(390, 250)
	_mode_list.size_flags_horizontal = Control.SIZE_FILL
	_mode_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_mode_list.allow_reselect = false
	_mode_list.tooltip_text = "Выберите лад, чтобы изучить его ноты, формулу и отличия. Выбранный лад используется на вкладках «Ступени» и «Редактор фразы»."
	_mode_list.item_selected.connect(_on_mode_selected)
	columns.add_child(_mode_list)

	var detail_panel = UiTheme.make_panel(UiTheme.PANEL, 14, 12, 8)
	detail_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.add_child(detail_panel)
	_detail_box = VBoxContainer.new()
	_detail_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_detail_box.add_theme_constant_override("separation", 8)
	detail_panel.add_child(_detail_box)

func refresh() -> void:
	if _mode_list == null or state == null:
		return
	var flat = bool(state.flat_display)
	var tonic = int(state.root_pc)

	_mode_list.set_block_signals(true)
	_mode_list.clear()
	var selected_index = -1
	for fit in state.fits:
		var fit_mode_id = str(fit["mode_id"])
		_mode_list.add_item("Подходит · %s" % Theory.mode_label(tonic, fit_mode_id, flat))
		var fit_index = _mode_list.item_count - 1
		_mode_list.set_item_metadata(fit_index, fit_mode_id)
		if fit_mode_id == str(state.mode_id):
			selected_index = fit_index
	for fit in state.partials:
		var partial_mode_id = str(fit["mode_id"])
		var missing_names = []
		for pc in fit["missing"]:
			missing_names.append(Theory.short_name(int(pc), flat))
		_mode_list.add_item("Не полностью · %s (нет %s)" % [Theory.mode_label(tonic, partial_mode_id, flat), ", ".join(missing_names)])
		var partial_index = _mode_list.item_count - 1
		_mode_list.set_item_metadata(partial_index, partial_mode_id)
		if partial_mode_id == str(state.mode_id):
			selected_index = partial_index
	if selected_index >= 0:
		_mode_list.select(selected_index)
	_mode_list.set_block_signals(false)

	if state.fits.size() > 0:
		var names = []
		for fit in state.fits:
			names.append(Theory.mode_label(tonic, str(fit["mode_id"]), flat))
		_info_label.text = "Полных совпадений: %d. Подходят: %s. Остальные лады показаны как неполные — их нельзя считать полностью совместимыми." % [state.fits.size(), "; ".join(names)]
		_info_label.add_theme_color_override("font_color", UiTheme.TEXT)
	else:
		_info_label.text = "Полных совпадений нет: ни один лад от этой ноты не содержит все ноты аккорда. Ниже — ближайшие неполные варианты; они не являются полностью подходящими."
		_info_label.add_theme_color_override("font_color", UiTheme.TENSION)

	_rebuild_detail(flat)

func _rebuild_detail(flat: bool) -> void:
	UiTheme.clear_children(_detail_box)
	var tonic = int(state.root_pc)
	var mode_id = str(state.mode_id)
	var mode = MusicData.mode_by_id(mode_id)
	var fit = state.fit_for_mode(mode_id)
	var chord_symbol = Theory.chord_symbol(tonic, str(state.chord_id), flat)

	var head = HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	_detail_box.add_child(head)
	var title = HelpLink.make_link_button("%s · %s" % [Theory.note_label(tonic, flat), Theory.mode_full_title(mode_id)], 19, UiTheme.TEXT, "mode_" + mode_id, state, "Открыть статью о ладе")
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	if not fit.is_empty():
		if bool(fit["full"]):
			head.add_child(UiTheme.make_chip("Подходит", UiTheme.STABLE_BG, UiTheme.STABLE_FG))
		else:
			head.add_child(UiTheme.make_chip("Неполное совпадение", UiTheme.TENSION_BG, UiTheme.TENSION_FG))

	_detail_box.add_child(HelpLink.make_link_button("Формула ступеней: %s   (b — бемоль, # — диез)" % str(mode["formula"]), 15, UiTheme.TEXT, "scale_degrees", state, "Справка: ступени лада"))

	var notes_flow = HFlowContainer.new()
	notes_flow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	notes_flow.add_theme_constant_override("h_separation", 8)
	notes_flow.add_theme_constant_override("v_separation", 8)
	_detail_box.add_child(notes_flow)
	var chord_pcs = Theory.chord_pcs(tonic, str(state.chord_id))
	for pc in Theory.scale_pcs(tonic, mode_id):
		var note = int(pc)
		var chip = null
		if note in chord_pcs:
			chip = UiTheme.make_chip("● " + Theory.note_label(note, flat), UiTheme.CHORD_BG, UiTheme.CHORD_FG)
			chip.tooltip_text = "Нота входит в выбранный аккорд"
		else:
			chip = UiTheme.make_chip("○ " + Theory.note_label(note, flat), UiTheme.SCALE_BG, UiTheme.SCALE_FG)
			chip.tooltip_text = "Нота лада, которой нет в выбранном аккорде"
		notes_flow.add_child(chip)
	_detail_box.add_child(UiTheme.make_label("● — ноты выбранного аккорда (жёлтые), ○ — остальные ноты лада (синие).", 13, UiTheme.MUTED))

	_detail_box.add_child(_make_body("Часто описывают как: %s. Это распространённые ассоциации, а не объективные или обязательные свойства лада. Подробнее: [[mode_%s|о ладе]] · [[interval_ear|как слышать лады]]." % [str(mode["mood"]), mode_id], 15, UiTheme.TEXT))
	_detail_box.add_child(UiTheme.make_label("Отличие от ионийского: %s." % Theory.mode_diff_details(tonic, mode_id, flat), 14, UiTheme.MUTED))
	if not fit.is_empty():
		_detail_box.add_child(_make_body("Почему предложен: " + Recommendations.fit_reason(fit, flat) + " Подробнее: [[chord_basics|аккорд]] · [[mode_scale_key|тоника и лад]].", 15, UiTheme.TEXT))

	var compare_panel = UiTheme.make_panel(UiTheme.PANEL_ALT, 12, 10, 8)
	_detail_box.add_child(compare_panel)
	var compare_box = VBoxContainer.new()
	compare_box.add_theme_constant_override("separation", 4)
	compare_panel.add_child(compare_box)
	if state.fits.size() > 0:
		compare_box.add_child(HelpLink.make_link_button("Чем отличаются подходящие лады", 16, UiTheme.TEXT, "modes_overview", state, "Справка: обзор диатонических ладов"))
		for fit_item in state.fits:
			var fit_mode_id = str(fit_item["mode_id"])
			var fit_line = "%s — %s." % [Theory.mode_label(tonic, fit_mode_id, flat), Theory.mode_diff_details(tonic, fit_mode_id, flat)]
			compare_box.add_child(_make_body(HelpLink.markup_from_plain("• " + fit_line, MODE_TERMS), 14, UiTheme.TEXT))
	else:
		compare_box.add_child(UiTheme.make_label("Полных совпадений нет", 16, UiTheme.TENSION, false))
		compare_box.add_child(_make_body("Ни один из семи ладов от этой ноты не содержит все ноты аккорда. В списке слева показаны ближайшие неполные варианты: используйте их для сравнения, а не как готовую рекомендацию. Подробнее: [[modes_overview|диатонические лады]] · [[chord_scale|аккорд и гамма]].", 14, UiTheme.TEXT))

	var other_panel = UiTheme.make_panel(UiTheme.PANEL_DARK, 12, 10, 8)
	_detail_box.add_child(other_panel)
	var other_box = VBoxContainer.new()
	other_box.add_theme_constant_override("separation", 4)
	other_panel.add_child(other_box)
	other_box.add_child(HelpLink.make_link_button("Другие тоники: тот же аккорд в других ладах", 16, UiTheme.TEXT, "mode_scale_key", state, "Справка: тоника и гармонический центр"))
	if state.shifted.size() > 0:
		other_box.add_child(_make_body("Одни и те же ноты звучат по-разному в зависимости от [[mode_scale_key|тоники]] и гармонического центра. Ниже — примеры, а не совет сменить центр.", 13, UiTheme.MUTED))
		var count = mini(6, state.shifted.size())
		for i in range(count):
			var other_fit = state.shifted[i]
			var other_tonic = int(other_fit["tonic_pc"])
			var other_line = "• %s: аккорд %s здесь — %s ступень. Тоника лада — %s, поэтому «домом» звучит %s, а не %s." % [
				Theory.mode_label(other_tonic, str(other_fit["mode_id"]), flat),
				chord_symbol,
				Theory.degree_roman(int(other_fit["degree"])),
				Theory.note_label(other_tonic, flat),
				Theory.short_name(other_tonic, flat),
				Theory.short_name(tonic, flat)
			]
			other_box.add_child(_make_body(HelpLink.markup_from_plain(other_line, MODE_TERMS), 14, UiTheme.TEXT))
		if state.shifted.size() > count:
			other_box.add_child(UiTheme.make_label("Показаны первые %d из %d примеров." % [count, state.shifted.size()], 13, UiTheme.MUTED))
	else:
		other_box.add_child(UiTheme.make_label("Полных совпадений с другими тониками среди диатонических ладов тоже нет.", 14, UiTheme.MUTED))

func _on_mode_selected(index: int) -> void:
	state.set_mode(str(_mode_list.get_item_metadata(index)))
