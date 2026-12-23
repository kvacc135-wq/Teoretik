extends RefCounted

static var language: String = "en"

static func set_language(code: String) -> void:
	if code == "ru" or code == "en":
		language = code

static func t(ru: String, en: String, params: Dictionary = {}) -> String:
	var template = en if language == "en" else ru
	if params.is_empty():
		return template
	return template.format(params, "{_}")

static func pick(value) -> String:
	if value is Dictionary:
		return str(value.get(language, value.get("ru", "")))
	return str(value)

static func field(entry: Dictionary, key: String) -> String:
	if language == "en":
		var en_key = key + "_en"
		if entry.has(en_key):
			return str(entry[en_key])
	return str(entry.get(key, ""))

static func _interval_name_en(name: String) -> String:
	if name == "основной тон":
		return "root"
	if name == "малая секунда":
		return "minor second"
	if name == "большая секунда":
		return "major second"
	if name == "малая терция":
		return "minor third"
	if name == "большая терция":
		return "major third"
	if name == "чистая кварта":
		return "perfect fourth"
	if name == "увеличенная кварта":
		return "augmented fourth"
	if name == "уменьшённая квинта":
		return "diminished fifth"
	if name == "чистая квинта":
		return "perfect fifth"
	if name == "увеличенная квинта":
		return "augmented fifth"
	if name == "уменьшённая септима":
		return "diminished seventh"
	if name == "малая септима":
		return "minor seventh"
	if name == "большая септима":
		return "major seventh"
	if name == "малая секста":
		return "minor sixth"
	if name == "большая секста":
		return "major sixth"
	if name == "чистая октава":
		return "perfect octave"
	if name == "нота аккорда":
		return "chord tone"
	return name

static func interval_name(canonical: String) -> String:
	return t(canonical, _interval_name_en(canonical))
