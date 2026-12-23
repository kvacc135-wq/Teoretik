extends ScrollContainer

const UiTheme = preload("res://scripts/ui/ui_theme.gd")
const Loc = preload("res://scripts/i18n/loc.gd")
const AppState = preload("res://scripts/app_state.gd")

var state = null
var audio = null

var _lang_opt: OptionButton = null
var _font_slider: HSlider = null
var _font_value_label: Label = null
var _flat_toggle: CheckButton = null
var _updating: bool = false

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

	content.add_child(UiTheme.make_label(Loc.t("Настройки", "Settings"), 22, UiTheme.TEXT, false))
	content.add_child(UiTheme.make_label(Loc.t("Здесь выбираются язык интерфейса, размер шрифта и обозначения нот. Остальные настройки звука и октав остаются в шапке.", "Choose the interface language, font size and note naming here. Sound and octave controls stay in the header."), 15, UiTheme.MUTED))

	# Язык.
	var lang_panel = UiTheme.make_panel(UiTheme.PANEL, 14, 12, 8)
	content.add_child(lang_panel)
	var lang_box = VBoxContainer.new()
	lang_box.add_theme_constant_override("separation", 8)
	lang_panel.add_child(lang_box)
	lang_box.add_child(UiTheme.make_label(Loc.t("Язык интерфейса", "Interface language"), 17, UiTheme.TEXT, false))
	_lang_opt = OptionButton.new()
	_lang_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lang_opt.add_item("Русский")
	_lang_opt.set_item_metadata(0, "ru")
	_lang_opt.add_item("English")
	_lang_opt.set_item_metadata(1, "en")
	_lang_opt.tooltip_text = Loc.t("Язык всех вкладок, подсказок и справки. После переключения интерфейс сразу обновится; выбранные аккорд, лад, фраза, шрифт и звук сохранятся.", "Language for all tabs, hints and the Help section. The interface updates immediately; your chord, mode, phrase, font size and sound settings are kept.")
	_lang_opt.item_selected.connect(_on_language_selected)
	lang_box.add_child(_lang_opt)
	lang_box.add_child(UiTheme.make_label(Loc.t("Переключение языка перестраивает интерфейс и справку; введённая фраза и выбранные параметры сохраняются.", "Switching the language rebuilds the interface and Help; your phrase and selected settings are preserved."), 13, UiTheme.MUTED))

	# Шрифт.
	var font_panel = UiTheme.make_panel(UiTheme.PANEL, 14, 12, 8)
	content.add_child(font_panel)
	var font_box = VBoxContainer.new()
	font_box.add_theme_constant_override("separation", 8)
	font_panel.add_child(font_box)
	font_box.add_child(UiTheme.make_label(Loc.t("Размер шрифта", "Font size"), 17, UiTheme.TEXT, false))
	var font_row = HBoxContainer.new()
	font_row.add_theme_constant_override("separation", 10)
	font_box.add_child(font_row)
	_font_slider = HSlider.new()
	_font_slider.min_value = AppState.FONT_SCALE_MIN
	_font_slider.max_value = AppState.FONT_SCALE_MAX
	_font_slider.step = 5
	_font_slider.custom_minimum_size = Vector2(260, 0)
	_font_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_font_slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_font_slider.tooltip_text = Loc.t("Масштаб всех шрифтов приложения: от 80% до 160%. Настройка сохраняется между запусками.", "Scales all fonts in the app from 80% to 160%. The setting is saved between sessions.")
	_font_slider.value_changed.connect(_on_font_scale_changed)
	font_row.add_child(_font_slider)
	_font_value_label = UiTheme.make_label("100%", 15, UiTheme.TEXT, false)
	_font_value_label.custom_minimum_size = Vector2(58, 0)
	_font_value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	font_row.add_child(_font_value_label)
	font_box.add_child(UiTheme.make_label(Loc.t("Ползунок увеличивает или уменьшает все подписи, кнопки, списки и текст справки.", "The slider enlarges or reduces every label, button, list and Help text."), 13, UiTheme.MUTED))

	# Обозначения нот.
	var notes_panel = UiTheme.make_panel(UiTheme.PANEL, 14, 12, 8)
	content.add_child(notes_panel)
	var notes_box = VBoxContainer.new()
	notes_box.add_theme_constant_override("separation", 8)
	notes_panel.add_child(notes_box)
	notes_box.add_child(UiTheme.make_label(Loc.t("Обозначения нот", "Note names"), 17, UiTheme.TEXT, false))
	_flat_toggle = CheckButton.new()
	_flat_toggle.text = Loc.t("Бемольные обозначения (Db вместо C#)", "Flat note names (Db instead of C#)")
	_flat_toggle.tooltip_text = Loc.t("Меняет только подписи нот: расчёт идёт по тем же 12 нотам. Например, C# будет показан как Db.", "Changes note labels only: calculations still use the same 12 notes. For example, C# will be shown as Db.")
	_flat_toggle.toggled.connect(_on_flat_toggled)
	notes_box.add_child(_flat_toggle)
	notes_box.add_child(UiTheme.make_label(Loc.t("Переключатель влияет на подписи нот во всех вкладках, включая аккорды, лады, фразу и табулатуру; на звучание он не влияет.", "This switch affects note names on every tab, including chords, modes, the phrase and tablature; it does not change the sound."), 13, UiTheme.MUTED))

func refresh() -> void:
	if _lang_opt == null or state == null:
		return
	_updating = true
	_lang_opt.set_block_signals(true)
	for i in range(_lang_opt.item_count):
		if str(_lang_opt.get_item_metadata(i)) == str(state.language):
			_lang_opt.select(i)
			break
	_lang_opt.set_block_signals(false)
	_font_slider.set_block_signals(true)
	_font_slider.value = float(state.font_scale_percent)
	_font_slider.set_block_signals(false)
	_font_value_label.text = "%d%%" % int(state.font_scale_percent)
	_flat_toggle.set_block_signals(true)
	_flat_toggle.button_pressed = bool(state.flat_display)
	_flat_toggle.set_block_signals(false)
	_updating = false

func _on_language_selected(index: int) -> void:
	if _updating:
		return
	state.set_language(str(_lang_opt.get_item_metadata(index)))

func _on_font_scale_changed(value: float) -> void:
	if _updating:
		return
	state.set_font_scale_percent(int(round(value)))

func _on_flat_toggled(pressed: bool) -> void:
	if _updating:
		return
	state.set_flat(pressed)
