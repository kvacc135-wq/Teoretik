extends RefCounted

const Ch01 = preload("res://scripts/help/ch01_guide_basics.gd")
const Ch02 = preload("res://scripts/help/ch02_intervals.gd")
const Ch03 = preload("res://scripts/help/ch03_chords.gd")
const Ch04 = preload("res://scripts/help/ch04_modes.gd")
const Ch05 = preload("res://scripts/help/ch05_circle.gd")
const Ch06 = preload("res://scripts/help/ch06_harmony.gd")
const Ch07 = preload("res://scripts/help/ch07_rhythm.gd")
const Ch08 = preload("res://scripts/help/ch08_guitar.gd")
const Ch09 = preload("res://scripts/help/ch09_practice.gd")
const Ch10 = preload("res://scripts/help/ch10_sources.gd")
const EnCh01 = preload("res://scripts/help/en/ch01_guide_basics.gd")
const EnCh02 = preload("res://scripts/help/en/ch02_intervals.gd")
const EnCh03 = preload("res://scripts/help/en/ch03_chords.gd")
const EnCh04 = preload("res://scripts/help/en/ch04_modes.gd")
const EnCh05 = preload("res://scripts/help/en/ch05_circle.gd")
const EnCh06 = preload("res://scripts/help/en/ch06_harmony.gd")
const EnCh07 = preload("res://scripts/help/en/ch07_rhythm.gd")
const EnCh08 = preload("res://scripts/help/en/ch08_guitar.gd")
const EnCh09 = preload("res://scripts/help/en/ch09_practice.gd")
const EnCh10 = preload("res://scripts/help/en/ch10_sources.gd")
const Loc = preload("res://scripts/i18n/loc.gd")

static var _chapters_cache: Dictionary = {}
static var _articles_cache: Dictionary = {}

static func _lang_code(lang: String) -> String:
	return Loc.language if lang == "" else lang

static func _ensure_cache(lang: String) -> void:
	if _chapters_cache.has(lang):
		return
	var chapter_list = []
	if lang == "en":
		chapter_list = [
			EnCh01.chapter(),
			EnCh02.chapter(),
			EnCh03.chapter(),
			EnCh04.chapter(),
			EnCh05.chapter(),
			EnCh06.chapter(),
			EnCh07.chapter(),
			EnCh08.chapter(),
			EnCh09.chapter(),
			EnCh10.chapter()
		]
	else:
		chapter_list = [
			Ch01.chapter(),
			Ch02.chapter(),
			Ch03.chapter(),
			Ch04.chapter(),
			Ch05.chapter(),
			Ch06.chapter(),
			Ch07.chapter(),
			Ch08.chapter(),
			Ch09.chapter(),
			Ch10.chapter()
		]
	var articles = {}
	for chapter in chapter_list:
		for article in chapter["articles"]:
			articles[str(article["id"])] = article
	_chapters_cache[lang] = chapter_list
	_articles_cache[lang] = articles

static func chapters(lang: String = "") -> Array:
	var code = _lang_code(lang)
	_ensure_cache(code)
	return _chapters_cache[code]

static func article_ids(lang: String = "") -> Array:
	var code = _lang_code(lang)
	_ensure_cache(code)
	return _articles_cache[code].keys()

static func has_article(article_id: String, lang: String = "") -> bool:
	var code = _lang_code(lang)
	_ensure_cache(code)
	return _articles_cache[code].has(article_id)

static func get_article(article_id: String, lang: String = "") -> Dictionary:
	var code = _lang_code(lang)
	_ensure_cache(code)
	return _articles_cache[code].get(article_id, {})
