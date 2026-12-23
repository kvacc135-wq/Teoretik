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

static var _chapters_cache: Array = []
static var _articles_cache: Dictionary = {}

static func _ensure_cache() -> void:
	if not _chapters_cache.is_empty():
		return
	var chapter_list = [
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
	_chapters_cache = chapter_list
	_articles_cache = articles

static func chapters() -> Array:
	_ensure_cache()
	return _chapters_cache

static func article_ids() -> Array:
	_ensure_cache()
	return _articles_cache.keys()

static func has_article(article_id: String) -> bool:
	_ensure_cache()
	return _articles_cache.has(article_id)

static func get_article(article_id: String) -> Dictionary:
	_ensure_cache()
	return _articles_cache.get(article_id, {})
