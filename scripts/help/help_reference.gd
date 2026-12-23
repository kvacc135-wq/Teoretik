extends RefCounted

const Theory = preload("res://scripts/music/theory.gd")

const INTERVALS = [
	{"short": "ч.1", "name": "чистая прима", "semitones": 0},
	{"short": "м.2", "name": "малая секунда", "semitones": 1},
	{"short": "б.2", "name": "большая секунда", "semitones": 2},
	{"short": "м.3", "name": "малая терция", "semitones": 3},
	{"short": "б.3", "name": "большая терция", "semitones": 4},
	{"short": "ч.4", "name": "чистая кварта", "semitones": 5},
	{"short": "ув.4", "name": "увеличенная кварта", "semitones": 6},
	{"short": "ум.5", "name": "уменьшённая квинта", "semitones": 6},
	{"short": "ч.5", "name": "чистая квинта", "semitones": 7},
	{"short": "ув.5", "name": "увеличенная квинта", "semitones": 8},
	{"short": "м.6", "name": "малая секста", "semitones": 8},
	{"short": "б.6", "name": "большая секста", "semitones": 9},
	{"short": "ум.7", "name": "уменьшённая септима", "semitones": 9},
	{"short": "м.7", "name": "малая септима", "semitones": 10},
	{"short": "б.7", "name": "большая септима", "semitones": 11},
	{"short": "ч.8", "name": "чистая октава", "semitones": 12}
]

const MODES_TABLE = [
	{"id": "ionian", "name": "Ионийский", "intervals": [0, 2, 4, 5, 7, 9, 11], "formula": "1 2 3 4 5 6 7", "characteristic": "базовая мажорная гамма"},
	{"id": "dorian", "name": "Дорийский", "intervals": [0, 2, 3, 5, 7, 9, 10], "formula": "1 2 b3 4 5 6 b7", "characteristic": "мажорная шестая в минорном контексте"},
	{"id": "phrygian", "name": "Фригийский", "intervals": [0, 1, 3, 5, 7, 8, 10], "formula": "1 b2 b3 4 5 b6 b7", "characteristic": "пониженная вторая ступень"},
	{"id": "lydian", "name": "Лидийский", "intervals": [0, 2, 4, 6, 7, 9, 11], "formula": "1 2 3 #4 5 6 7", "characteristic": "повышенная четвёртая ступень"},
	{"id": "mixolydian", "name": "Миксолидийский", "intervals": [0, 2, 4, 5, 7, 9, 10], "formula": "1 2 3 4 5 6 b7", "characteristic": "пониженная седьмая ступень"},
	{"id": "aeolian", "name": "Эолийский", "intervals": [0, 2, 3, 5, 7, 8, 10], "formula": "1 2 b3 4 5 b6 b7", "characteristic": "натуральный минор"},
	{"id": "locrian", "name": "Локрийский", "intervals": [0, 1, 3, 5, 6, 8, 10], "formula": "1 b2 b3 4 b5 b6 b7", "characteristic": "пониженная пятая ступень"}
]

const SHARP_ORDER = ["F", "C", "G", "D", "A", "E", "B"]
const FLAT_ORDER = ["B", "E", "A", "D", "G", "C", "F"]

# Порядок: от 7 бемолей к 7 диезам. count > 0 — диезы, count < 0 — бемоли.
const CIRCLE_TABLE = [
	{"count": -7, "major": "Cb", "minor": "Abm", "major_pc": 11, "minor_pc": 8},
	{"count": -6, "major": "Gb", "minor": "Ebm", "major_pc": 6, "minor_pc": 3},
	{"count": -5, "major": "Db", "minor": "Bbm", "major_pc": 1, "minor_pc": 10},
	{"count": -4, "major": "Ab", "minor": "Fm", "major_pc": 8, "minor_pc": 5},
	{"count": -3, "major": "Eb", "minor": "Cm", "major_pc": 3, "minor_pc": 0},
	{"count": -2, "major": "Bb", "minor": "Gm", "major_pc": 10, "minor_pc": 7},
	{"count": -1, "major": "F", "minor": "Dm", "major_pc": 5, "minor_pc": 2},
	{"count": 0, "major": "C", "minor": "Am", "major_pc": 0, "minor_pc": 9},
	{"count": 1, "major": "G", "minor": "Em", "major_pc": 7, "minor_pc": 4},
	{"count": 2, "major": "D", "minor": "Bm", "major_pc": 2, "minor_pc": 11},
	{"count": 3, "major": "A", "minor": "F#m", "major_pc": 9, "minor_pc": 6},
	{"count": 4, "major": "E", "minor": "C#m", "major_pc": 4, "minor_pc": 1},
	{"count": 5, "major": "B", "minor": "G#m", "major_pc": 11, "minor_pc": 8},
	{"count": 6, "major": "F#", "minor": "D#m", "major_pc": 6, "minor_pc": 3},
	{"count": 7, "major": "C#", "minor": "A#m", "major_pc": 1, "minor_pc": 10}
]

const TRIAD_FORMULAS = [
	{"id": "major", "name": "Мажорное", "intervals": [0, 4, 7], "steps": "б.3 + м.3"},
	{"id": "minor", "name": "Минорное", "intervals": [0, 3, 7], "steps": "м.3 + б.3"},
	{"id": "dim", "name": "Уменьшённое", "intervals": [0, 3, 6], "steps": "м.3 + м.3"},
	{"id": "aug", "name": "Увеличенное", "intervals": [0, 4, 8], "steps": "б.3 + б.3"}
]

const SEVENTH_FORMULAS = [
	{"id": "maj7", "name": "Большой мажорный (maj7)", "intervals": [0, 4, 7, 11], "steps": "б.3 + м.3 + б.3"},
	{"id": "7", "name": "Малый мажорный / доминантсептаккорд (7)", "intervals": [0, 4, 7, 10], "steps": "б.3 + м.3 + м.3"},
	{"id": "m7", "name": "Малый минорный (m7)", "intervals": [0, 3, 7, 10], "steps": "м.3 + б.3 + м.3"},
	{"id": "mMaj7", "name": "Большой минорный (mMaj7)", "intervals": [0, 3, 7, 11], "steps": "м.3 + б.3 + б.3"},
	{"id": "m7b5", "name": "Малый вводный / полууменьшённый (m7b5)", "intervals": [0, 3, 6, 10], "steps": "м.3 + м.3 + б.3"},
	{"id": "dim7", "name": "Уменьшённый (dim7)", "intervals": [0, 3, 6, 9], "steps": "м.3 + м.3 + м.3"},
	{"id": "aug7", "name": "Увеличенный (aug7)", "intervals": [0, 4, 8, 10], "steps": "б.3 + б.3 + м.3"},
	{"id": "augmaj7", "name": "Большой увеличенный (augmaj7)", "intervals": [0, 4, 8, 11], "steps": "б.3 + б.3 + б.3"}
]

static func accidentals_label(count: int) -> String:
	if count == 0:
		return "0"
	if count > 0:
		return "%d#" % count
	return "%db" % absi(count)

static func interval_table_text() -> String:
	var lines = ["Таблица простых интервалов (от любой ноты вверх):"]
	for item in INTERVALS:
		lines.append("• %s — %s — %s" % [str(item["short"]), str(item["name"]), Theory.semitones_text(int(item["semitones"]))])
	return "\n".join(lines)

static func modes_table_text() -> String:
	var lines = ["Сводка диатонических ладов:"]
	for item in MODES_TABLE:
		lines.append("• %s — %s — %s" % [str(item["name"]), str(item["formula"]), str(item["characteristic"])])
	return "\n".join(lines)

static func circle_table_text() -> String:
	var lines = ["Знаков при ключе | Мажор | Параллельный минор"]
	for item in CIRCLE_TABLE:
		lines.append("%s | %s | %s" % [accidentals_label(int(item["count"])), str(item["major"]), str(item["minor"])])
	return "\n".join(lines)

static func triad_table_text() -> String:
	var lines = ["Трезвучия (интервалы от корня и шаги по терциям):"]
	for item in TRIAD_FORMULAS:
		lines.append("• %s — %s — полутоны %s" % [str(item["name"]), str(item["steps"]), str(item["intervals"])])
	return "\n".join(lines)

static func seventh_table_text() -> String:
	var lines = ["Септаккорды (интервалы от корня и шаги по терциям):"]
	for item in SEVENTH_FORMULAS:
		lines.append("• %s — %s — полутоны %s" % [str(item["name"]), str(item["steps"]), str(item["intervals"])])
	return "\n".join(lines)
