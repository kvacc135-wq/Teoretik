extends RefCounted

const SHARP_NAMES = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]
const FLAT_NAMES = ["C", "Db", "D", "Eb", "E", "F", "Gb", "G", "Ab", "A", "Bb", "B"]
const RU_SHARP = ["До", "До-диез", "Ре", "Ре-диез", "Ми", "Фа", "Фа-диез", "Соль", "Соль-диез", "Ля", "Ля-диез", "Си"]
const RU_FLAT = ["До", "Ре-бемоль", "Ре", "Ми-бемоль", "Ми", "Фа", "Соль-бемоль", "Соль", "Ля-бемоль", "Ля", "Си-бемоль", "Си"]

const CHORD_TYPES = [
	{
		"id": "major",
		"name": "Мажорный",
		"symbol": "",
		"intervals": [0, 4, 7],
		"root_intervals": ["основной тон", "большая терция", "чистая квинта"],
		"step_intervals": ["большая терция", "малая терция"],
		"desc_help": "[[triads|Мажорный аккорд]]: от корня [[interval_third|большая терция]] и [[interval_fifth|чистая квинта]]. Часто звучит светло и устойчиво.",
		"desc": "Мажорный аккорд: от корня большая терция и чистая квинта. Часто звучит светло и устойчиво.",
		"name_en": "Major",
		"desc_en": "Major chord: a major third and a perfect fifth above the root. It often sounds bright and stable.",
		"desc_help_en": "[[triads|Major chord]]: a [[interval_third|major third]] and a [[interval_fifth|perfect fifth]] from the root. It often sounds bright and stable."
	},
	{
		"id": "minor",
		"name": "Минорный",
		"symbol": "m",
		"intervals": [0, 3, 7],
		"root_intervals": ["основной тон", "малая терция", "чистая квинта"],
		"step_intervals": ["малая терция", "большая терция"],
		"desc_help": "[[triads|Минорный аккорд]]: от корня [[interval_third|малая терция]] и [[interval_fifth|чистая квинта]]. Часто звучит темнее мажорного.",
		"desc": "Минорный аккорд: от корня малая терция и чистая квинта. Часто звучит темнее мажорного.",
		"name_en": "Minor",
		"desc_en": "Minor chord: a minor third and a perfect fifth above the root. It often sounds darker than a major chord.",
		"desc_help_en": "[[triads|Minor chord]]: a [[interval_third|minor third]] and a [[interval_fifth|perfect fifth]] from the root. It often sounds darker than a major chord."
	},
	{
		"id": "dim",
		"name": "Уменьшённый",
		"symbol": "dim",
		"intervals": [0, 3, 6],
		"root_intervals": ["основной тон", "малая терция", "уменьшённая квинта"],
		"step_intervals": ["малая терция", "малая терция"],
		"desc_help": "[[triads|Уменьшённое трезвучие]]: две [[interval_third|малые терции]]. Звучит неустойчиво и напряжённо.",
		"desc": "Уменьшённое трезвучие: две малые терции. Звучит неустойчиво и напряжённо.",
		"name_en": "Diminished",
		"desc_en": "Diminished triad: two minor thirds. It sounds unstable and tense.",
		"desc_help_en": "[[triads|Diminished triad]]: two [[interval_third|minor thirds]]. It sounds unstable and tense."
	},
	{
		"id": "aug",
		"name": "Увеличенный",
		"symbol": "aug",
		"intervals": [0, 4, 8],
		"root_intervals": ["основной тон", "большая терция", "увеличенная квинта"],
		"step_intervals": ["большая терция", "большая терция"],
		"desc_help": "[[triads|Увеличенное трезвучие]]: две [[interval_third|большие терции]]. Звучит ярко и неоднозначно; в диатонических ладах целиком обычно не встречается.",
		"desc": "Увеличенное трезвучие: две большие терции. Звучит ярко и неоднозначно; в диатонических ладах целиком обычно не встречается.",
		"name_en": "Augmented",
		"desc_en": "Augmented triad: two major thirds. It sounds bright and ambiguous; in diatonic modes it usually does not appear as a whole.",
		"desc_help_en": "[[triads|Augmented triad]]: two [[interval_third|major thirds]]. It sounds bright and ambiguous; in diatonic modes it usually does not appear as a whole."
	},
	{
		"id": "sus2",
		"name": "Sus2 (без терции)",
		"symbol": "sus2",
		"intervals": [0, 2, 7],
		"root_intervals": ["основной тон", "большая секунда", "чистая квинта"],
		"step_intervals": ["большая секунда", "чистая кварта"],
		"desc_help": "Вместо терции — вторая ступень ([[interval_second|секунда]]). Аккорд не делится на мажор и минор и звучит открыто. Подробнее: [[sus_chords|sus2 и sus4]].",
		"desc": "Вместо терции — вторая ступень (секунда). Аккорд не делится на мажор и минор и звучит открыто.",
		"name_en": "Sus2 (no third)",
		"desc_en": "The third is replaced by the second. The chord is neither major nor minor and sounds open.",
		"desc_help_en": "The third is replaced by the second ([[interval_second|a major second]]). The chord is neither major nor minor and sounds open. More: [[sus_chords|sus2 and sus4]]."
	},
	{
		"id": "sus4",
		"name": "Sus4 (без терции)",
		"symbol": "sus4",
		"intervals": [0, 5, 7],
		"root_intervals": ["основной тон", "чистая кварта", "чистая квинта"],
		"step_intervals": ["чистая кварта", "большая секунда"],
		"desc_help": "Вместо терции — четвёртая ступень ([[interval_fourth|кварта]]). Аккорд нейтрален по наклонению и часто просит разрешения. Подробнее: [[sus_chords|sus2 и sus4]].",
		"desc": "Вместо терции — четвёртая ступень (кварта). Аккорд нейтрален по наклонению и часто просит разрешения.",
		"name_en": "Sus4 (no third)",
		"desc_en": "The third is replaced by the fourth. The chord has no major or minor quality and often asks for resolution.",
		"desc_help_en": "The third is replaced by the fourth ([[interval_fourth|a perfect fourth]]). The chord has no major or minor quality and often asks for resolution. More: [[sus_chords|sus2 and sus4]]."
	},
	{
		"id": "7",
		"name": "Доминантсептаккорд (7)",
		"symbol": "7",
		"intervals": [0, 4, 7, 10],
		"root_intervals": ["основной тон", "большая терция", "чистая квинта", "малая септима"],
		"step_intervals": ["большая терция", "малая терция", "малая терция"],
		"desc_help": "[[triads|Мажорное трезвучие]] с [[interval_seventh|малой седьмой]]. Классический [[sevenths|септаккорд]] напряжения, который часто ведёт к тонике.",
		"desc": "Мажорное трезвучие с малой седьмой. Классический аккорд напряжения, который часто ведёт к тонике.",
		"name_en": "Dominant seventh (7)",
		"desc_en": "A major triad with a minor seventh. A classic tension chord that often leads to the tonic.",
		"desc_help_en": "A [[triads|major triad]] with a [[interval_seventh|minor seventh]]. A classic [[sevenths|seventh chord]] of tension that often leads to the tonic."
	},
	{
		"id": "maj7",
		"name": "Большой септаккорд (maj7)",
		"symbol": "maj7",
		"intervals": [0, 4, 7, 11],
		"root_intervals": ["основной тон", "большая терция", "чистая квинта", "большая септима"],
		"step_intervals": ["большая терция", "малая терция", "большая терция"],
		"desc_help": "[[triads|Мажорное трезвучие]] с [[interval_seventh|большой седьмой]]. Мягче и красочнее обычного мажора. Подробнее: [[sevenths|септаккорды]].",
		"desc": "Мажорное трезвучие с большой седьмой. Мягче и красочнее обычного мажора.",
		"name_en": "Major seventh (maj7)",
		"desc_en": "A major triad with a major seventh. Softer and more colorful than a plain major chord.",
		"desc_help_en": "A [[triads|major triad]] with a [[interval_seventh|major seventh]]. Softer and more colorful than a plain major chord. More: [[sevenths|seventh chords]]."
	},
	{
		"id": "m7",
		"name": "Малый минорный септаккорд (m7)",
		"symbol": "m7",
		"intervals": [0, 3, 7, 10],
		"root_intervals": ["основной тон", "малая терция", "чистая квинта", "малая септима"],
		"step_intervals": ["малая терция", "большая терция", "малая терция"],
		"desc_help": "[[triads|Минорное трезвучие]] с [[interval_seventh|малой седьмой]]. Частый «спокойный» минорный аккорд. Подробнее: [[sevenths|септаккорды]].",
		"desc": "Минорное трезвучие с малой седьмой. Частый «спокойный» минорный аккорд.",
		"name_en": "Minor seventh (m7)",
		"desc_en": "A minor triad with a minor seventh. A common relaxed minor chord.",
		"desc_help_en": "A [[triads|minor triad]] with a [[interval_seventh|minor seventh]]. A common relaxed minor chord. More: [[sevenths|seventh chords]]."
	},
	{
		"id": "m7b5",
		"name": "Малый вводный (m7b5)",
		"symbol": "m7b5",
		"intervals": [0, 3, 6, 10],
		"root_intervals": ["основной тон", "малая терция", "уменьшённая квинта", "малая септима"],
		"step_intervals": ["малая терция", "малая терция", "большая терция"],
		"desc_help": "[[triads|Минорное трезвучие]] с [[interval_fifth|понижённой квинтой]] и [[interval_seventh|малой седьмой]]. Неустойчивый аккорд, характерный для локрийского и минорных ладов. Подробнее: [[sevenths|септаккорды]].",
		"desc": "Минорное трезвучие с понижённой квинтой и малой седьмой. Неустойчивый аккорд, характерный для локрийского и минорных ладов.",
		"name_en": "Half-diminished seventh (m7b5)",
		"desc_en": "A minor triad with a lowered fifth and a minor seventh. An unstable chord typical of Locrian and minor modes.",
		"desc_help_en": "A [[triads|minor triad]] with a [[interval_fifth|flattened fifth]] and a [[interval_seventh|minor seventh]]. An unstable chord typical of Locrian and minor modes. More: [[sevenths|seventh chords]]."
	},
	{
		"id": "dim7",
		"name": "Уменьшённый септаккорд (dim7)",
		"symbol": "dim7",
		"intervals": [0, 3, 6, 9],
		"root_intervals": ["основной тон", "малая терция", "уменьшённая квинта", "уменьшённая септима"],
		"step_intervals": ["малая терция", "малая терция", "малая терция"],
		"desc_help": "[[triads|Уменьшённое трезвучие]] с [[interval_seventh|уменьшённой седьмой]]. Сильное напряжение; в диатонических ладах целиком обычно не встречается. Подробнее: [[sevenths|септаккорды]].",
		"desc": "Уменьшённое трезвучие с уменьшённой седьмой. Сильное напряжение; в диатонических ладах целиком обычно не встречается.",
		"name_en": "Diminished seventh (dim7)",
		"desc_en": "A diminished triad with a diminished seventh. Strong tension; in diatonic modes it usually does not appear as a whole.",
		"desc_help_en": "A [[triads|diminished triad]] with a [[interval_seventh|diminished seventh]]. Strong tension; in diatonic modes it usually does not appear as a whole. More: [[sevenths|seventh chords]]."
	}
]

const MODES = [
	{
		"id": "ionian",
		"name": "Ионийский",
		"short": "ионийский",
		"alias": "натуральный мажор",
		"intervals": [0, 2, 4, 5, 7, 9, 11],
		"formula": "1 2 3 4 5 6 7",
		"mood": "светлое, устойчивое, «домашнее» звучание",
		"name_en": "Ionian", "short_en": "Ionian", "alias_en": "natural major",
		"mood_en": "bright, stable, “at home” sound"
	},
	{
		"id": "dorian",
		"name": "Дорийский",
		"short": "дорийский",
		"alias": "",
		"intervals": [0, 2, 3, 5, 7, 9, 10],
		"formula": "1 2 b3 4 5 6 b7",
		"mood": "минор с мажорной шестой; мягкий, «светлый» минор, часто с фольклорным оттенком",
		"name_en": "Dorian", "short_en": "Dorian", "alias_en": "",
		"mood_en": "minor with a major sixth; mellow, slightly brighter minor, often with a folk flavor"
	},
	{
		"id": "phrygian",
		"name": "Фригийский",
		"short": "фригийский",
		"alias": "",
		"intervals": [0, 1, 3, 5, 7, 8, 10],
		"formula": "1 b2 b3 4 5 b6 b7",
		"mood": "минор с пониженной второй; мрачноватый, напряжённый, часто с «испанским» оттенком",
		"name_en": "Phrygian", "short_en": "Phrygian", "alias_en": "",
		"mood_en": "minor with a lowered second; dark, tense, often with a Spanish flavor"
	},
	{
		"id": "lydian",
		"name": "Лидийский",
		"short": "лидийский",
		"alias": "",
		"intervals": [0, 2, 4, 6, 7, 9, 11],
		"formula": "1 2 3 #4 5 6 7",
		"mood": "мажор с повышенной четвёртой; светлый, «парящий», мечтательный",
		"name_en": "Lydian", "short_en": "Lydian", "alias_en": "",
		"mood_en": "major with a raised fourth; bright, floating, dreamy"
	},
	{
		"id": "mixolydian",
		"name": "Миксолидийский",
		"short": "миксолидийский",
		"alias": "",
		"intervals": [0, 2, 4, 5, 7, 9, 10],
		"formula": "1 2 3 4 5 6 b7",
		"mood": "мажор с пониженной седьмой; тёплый, «роковый», мягче тянет к тонике",
		"name_en": "Mixolydian", "short_en": "Mixolydian", "alias_en": "",
		"mood_en": "major with a lowered seventh; warm, rock/bluesy, with a gentler pull to the tonic"
	},
	{
		"id": "aeolian",
		"name": "Эолийский",
		"short": "эолийский",
		"alias": "натуральный минор",
		"intervals": [0, 2, 3, 5, 7, 8, 10],
		"formula": "1 2 b3 4 5 b6 b7",
		"mood": "тёмный, грустный, устойчивый минор",
		"name_en": "Aeolian", "short_en": "Aeolian", "alias_en": "natural minor",
		"mood_en": "dark, sad, stable minor"
	},
	{
		"id": "locrian",
		"name": "Локрийский",
		"short": "локрийский",
		"alias": "",
		"intervals": [0, 1, 3, 5, 6, 8, 10],
		"formula": "1 b2 b3 4 b5 b6 b7",
		"mood": "пониженная квинта в тонике; самый неустойчивый, тревожный",
		"name_en": "Locrian", "short_en": "Locrian", "alias_en": "",
		"mood_en": "lowered fifth in the tonic chord; the most unstable, anxious mode"
	}
]

static func chord_by_id(id: String) -> Dictionary:
	for c in CHORD_TYPES:
		if c["id"] == id:
			return c
	return CHORD_TYPES[0]

static func mode_by_id(id: String) -> Dictionary:
	for m in MODES:
		if m["id"] == id:
			return m
	return MODES[0]

static func mode_index(id: String) -> int:
	for i in range(MODES.size()):
		if MODES[i]["id"] == id:
			return i
	return -1

static func has_mode(id: String) -> bool:
	return mode_index(id) >= 0

static func has_chord(id: String) -> bool:
	for c in CHORD_TYPES:
		if c["id"] == id:
			return true
	return false
