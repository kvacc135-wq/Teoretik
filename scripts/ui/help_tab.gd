extends ScrollContainer

signal back_requested

const UiTheme = preload("res://scripts/ui/ui_theme.gd")
const HelpLink = preload("res://scripts/ui/help_link.gd")
const GlossaryText = preload("res://scripts/ui/glossary_text.gd")
const HelpContent = preload("res://scripts/help/help_content.gd")
const Loc = preload("res://scripts/i18n/loc.gd")

var state = null
var audio = null

var _content: VBoxContainer = null
var _back_btn: Button = null
var _toc_box: HFlowContainer = null
var _article_panels: Dictionary = {}

func _ready() -> void:
	horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	_build()

func refresh() -> void:
	pass

func _make_intro() -> GlossaryText:
	var text = GlossaryText.new()
	text.setup(Loc.t("Здесь собрана теория музыки, которая помогает пользоваться приложением и расти дальше. Главы идут последовательно: основы звука и нот, интервалы, аккорды, лады и тональности, кварто-квинтовый круг, гармония, ритм, гитара и практика. Термины-ссылки в тексте меняют цвет при наведении, а по клику открывают нужную статью. Кнопка «← Назад» возвращает на вкладку, с которой вы пришли. Начать удобно с [[help_guide|введения]] или сразу перейти к [[interval_basics|интервалам]] и [[chord_basics|аккордам]].", "This section collects the music theory that helps you use the app and grow further. The chapters follow a sequence: sound and notes, intervals, chords, modes and keys, the circle of fifths, harmony, rhythm, guitar and practice. Link terms change color on hover and open the relevant article when clicked. The “← Back” button returns to the tab you came from. It is convenient to start with the [[help_guide|introduction]] or go straight to [[interval_basics|intervals]] and [[chord_basics|chords]]."), 15, UiTheme.TEXT, Callable(state, "request_help"))
	return text

func _build() -> void:
	_content = VBoxContainer.new()
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content.add_theme_constant_override("separation", 12)
	add_child(_content)

	var top = HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	_content.add_child(top)
	_back_btn = Button.new()
	_back_btn.text = Loc.t("← Назад", "← Back")
	_back_btn.tooltip_text = Loc.t("Вернуться на вкладку, с которой открыли справку.", "Return to the tab from which you opened Help.")
	_back_btn.visible = false
	_back_btn.pressed.connect(_on_back_pressed)
	top.add_child(_back_btn)
	var title = UiTheme.make_label(Loc.t("Справка", "Help"), 24, UiTheme.TEXT, false)
	top.add_child(title)
	var spacer = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(spacer)
	var toc_btn = Button.new()
	toc_btn.text = Loc.t("К содержанию", "Back to contents")
	toc_btn.tooltip_text = Loc.t("Прокрутить справку к началу.", "Scroll Help back to the top.")
	toc_btn.pressed.connect(_on_toc_pressed)
	top.add_child(toc_btn)

	_content.add_child(_make_intro())

	var toc_panel = UiTheme.make_panel(UiTheme.PANEL, 14, 12, 8)
	toc_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content.add_child(toc_panel)
	var toc_inner = VBoxContainer.new()
	toc_inner.add_theme_constant_override("separation", 8)
	toc_panel.add_child(toc_inner)
	toc_inner.add_child(UiTheme.make_label(Loc.t("Содержание", "Contents"), 18, UiTheme.TEXT, false))
	_toc_box = HFlowContainer.new()
	_toc_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_toc_box.add_theme_constant_override("h_separation", 14)
	_toc_box.add_theme_constant_override("v_separation", 6)
	toc_inner.add_child(_toc_box)

	for chapter in HelpContent.chapters():
		var chapter_title = str(chapter["title"])
		var articles = chapter["articles"]
		if articles.is_empty():
			continue
		var first_id = str(articles[0]["id"])
		_toc_box.add_child(HelpLink.make_link_button(chapter_title, 14, UiTheme.TEXT, first_id, state, Loc.t("Перейти к началу главы", "Go to the start of the chapter")))

	for chapter in HelpContent.chapters():
		var gap = Control.new()
		gap.custom_minimum_size = Vector2(0, 6)
		_content.add_child(gap)
		_content.add_child(UiTheme.make_label(str(chapter["title"]), 22, UiTheme.ACCENT, true))
		for article in chapter["articles"]:
			var article_id = str(article["id"])
			var panel = UiTheme.make_panel(UiTheme.PANEL, 14, 12, 8)
			panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			var box = VBoxContainer.new()
			box.add_theme_constant_override("separation", 6)
			panel.add_child(box)
			box.add_child(UiTheme.make_label(str(article["title"]), 19, UiTheme.TEXT, true))
			var body = GlossaryText.new()
			body.setup(str(article["body"]), 15, UiTheme.TEXT, Callable(state, "request_help"))
			box.add_child(body)
			_content.add_child(panel)
			_article_panels[article_id] = panel

func set_return_tab(tab_index: int) -> void:
	if _back_btn != null:
		_back_btn.visible = tab_index >= 0

func open_article(article_id: String) -> void:
	if not _article_panels.has(article_id):
		return
	for id in _article_panels.keys():
		var panel = _article_panels[id]
		var is_target = str(id) == article_id
		var border = UiTheme.ACCENT if is_target else Color.TRANSPARENT
		var width = 2 if is_target else 0
		panel.add_theme_stylebox_override("panel", UiTheme.panel_box(UiTheme.PANEL, 8, 14, 12, border, width))
	call_deferred("_scroll_to_panel", _article_panels[article_id])

func _scroll_to_panel(panel: Control) -> void:
	if panel == null or not is_instance_valid(panel):
		return
	await get_tree().process_frame
	if not is_instance_valid(panel):
		return
	var offset = panel.global_position.y - _content.global_position.y
	scroll_vertical = maxi(0, int(offset) - 8)

func _on_back_pressed() -> void:
	back_requested.emit()

func _on_toc_pressed() -> void:
	scroll_vertical = 0
