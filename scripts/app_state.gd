extends RefCounted

const MusicData = preload("res://scripts/music/music_data.gd")
const Theory = preload("res://scripts/music/theory.gd")
const Recommendations = preload("res://scripts/music/recommendations.gd")
const PhraseModel = preload("res://scripts/music/phrase_model.gd")

const FONT_SCALE_MIN := 80
const FONT_SCALE_MAX := 160
const FONT_SCALE_DEFAULT := 100
const CHORD_DELAY_MIN := 0
const CHORD_DELAY_MAX := 120
const CHORD_DELAY_STEP := 5
const CHORD_DELAY_DEFAULT := 25

signal changed(what: String)
signal help_requested(article_id: String)

var language: String = "en"
var font_scale_percent: int = 100
var root_pc: int = 0
var chord_id: String = "major"
var mode_id: String = "ionian"
var flat_display: bool = false
var sound_source: String = "bass"
var chord_octave: int = 4
var melody_octave: int = 4
var chord_inversion: int = 0
var guitar_shape_mode: String = "auto"
var chord_delay_ms: int = CHORD_DELAY_DEFAULT
var phrase = null

var fit_result: Dictionary = {}
var fits: Array = []
var partials: Array = []
var shifted: Array = []

func _init() -> void:
	phrase = PhraseModel.new()
	recompute_fits()

func recompute_fits() -> void:
	fit_result = Recommendations.evaluate_modes(root_pc, chord_id)
	fits = fit_result["fits"]
	partials = fit_result["partials"]
	shifted = fit_result["shifted"]
	var current_ok = false
	for fit in fits:
		if str(fit["mode_id"]) == mode_id:
			current_ok = true
			break
	if not current_ok:
		if fits.size() > 0:
			mode_id = str(fits[0]["mode_id"])
		elif partials.size() > 0:
			mode_id = str(partials[0]["mode_id"])
		else:
			mode_id = "ionian"

func set_root(pc: int) -> void:
	var value = posmod(pc, 12)
	if value == root_pc:
		return
	root_pc = value
	recompute_fits()
	changed.emit("material")

func set_chord(id: String) -> void:
	if not MusicData.has_chord(id):
		return
	if id == chord_id:
		return
	chord_id = id
	var max_inversion = Theory.chord_tone_count(id) - 1
	if chord_inversion > max_inversion:
		chord_inversion = 0
	recompute_fits()
	changed.emit("material")

func set_mode(id: String) -> void:
	if not MusicData.has_mode(id):
		return
	if id == mode_id:
		return
	mode_id = id
	changed.emit("mode")

func set_flat(value: bool) -> void:
	if value == flat_display:
		return
	flat_display = value
	changed.emit("display")

func set_language(id: String) -> void:
	if id != "ru" and id != "en":
		return
	if id == language:
		return
	language = id
	changed.emit("language")

func set_font_scale_percent(value: int) -> void:
	var clamped = clampi(value, FONT_SCALE_MIN, FONT_SCALE_MAX)
	if clamped == font_scale_percent:
		return
	font_scale_percent = clamped
	changed.emit("font")

func set_guitar_shape_mode(id: String) -> void:
	if id != "auto" and id != "low" and id != "high":
		return
	if id == guitar_shape_mode:
		return
	guitar_shape_mode = id
	changed.emit("guitar_shapes")

func set_chord_delay_ms(value: int) -> void:
	var clamped = clampi(value, CHORD_DELAY_MIN, CHORD_DELAY_MAX)
	if clamped == chord_delay_ms:
		return
	chord_delay_ms = clamped
	changed.emit("chord_delay")

static func default_octave_for_source(source: String) -> int:
	return 3 if source == "guitar" else 4

func set_sound_source(id: String) -> void:
	if id != "bass" and id != "guitar":
		return
	if id == sound_source:
		return
	var old_default = default_octave_for_source(sound_source)
	var new_default = default_octave_for_source(id)
	sound_source = id
	var octaves_changed = false
	if chord_octave == old_default and melody_octave == old_default and new_default != old_default:
		chord_octave = new_default
		melody_octave = new_default
		octaves_changed = true
	changed.emit("sound")
	if octaves_changed:
		changed.emit("octave")

func set_chord_octave(value: int) -> void:
	var clamped = clampi(value, Theory.MIN_OCTAVE, Theory.MAX_OCTAVE)
	if clamped == chord_octave:
		return
	chord_octave = clamped
	changed.emit("octave")

func set_melody_octave(value: int) -> void:
	var clamped = clampi(value, Theory.MIN_OCTAVE, Theory.MAX_OCTAVE)
	if clamped == melody_octave:
		return
	melody_octave = clamped
	changed.emit("octave")

func set_chord_inversion(value: int) -> void:
	var max_inversion = Theory.chord_tone_count(chord_id) - 1
	var clamped = clampi(value, 0, max_inversion)
	if clamped == chord_inversion:
		return
	chord_inversion = clamped
	changed.emit("inversion")

func request_help(article_id: String) -> void:
	help_requested.emit(article_id)

func fit_for_mode(id: String) -> Dictionary:
	for fit in fits:
		if str(fit["mode_id"]) == id:
			return fit
	for fit in partials:
		if str(fit["mode_id"]) == id:
			return fit
	return {}
