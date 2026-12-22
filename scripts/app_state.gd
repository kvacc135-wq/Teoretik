extends RefCounted

const MusicData = preload("res://scripts/music/music_data.gd")
const Recommendations = preload("res://scripts/music/recommendations.gd")
const PhraseModel = preload("res://scripts/music/phrase_model.gd")

signal changed(what: String)

var root_pc: int = 0
var chord_id: String = "major"
var mode_id: String = "ionian"
var flat_display: bool = false
var bpm: int = 90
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

func fit_for_mode(id: String) -> Dictionary:
	for fit in fits:
		if str(fit["mode_id"]) == id:
			return fit
	for fit in partials:
		if str(fit["mode_id"]) == id:
			return fit
	return {}
