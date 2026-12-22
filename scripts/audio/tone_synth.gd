extends RefCounted

const SAMPLE_RATE := 22050
const TAIL_SEC := 0.10
const SUSTAIN := 0.8
const PEAK := 0.7

static func _empty_stream() -> AudioStreamWAV:
	var stream = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	stream.data = PackedByteArray()
	return stream

static func render(events: Array, bpm: float) -> AudioStreamWAV:
	if events.is_empty() or bpm <= 0.0:
		return _empty_stream()

	var max_end = 0.0
	for ev in events:
		var end_beat = float(ev.get("beat", 0.0)) + float(ev.get("duration", 0.0))
		if end_beat > max_end:
			max_end = end_beat
	if max_end <= 0.0:
		return _empty_stream()

	var seconds = max_end * 60.0 / bpm + TAIL_SEC
	var total_frames = int(ceil(seconds * float(SAMPLE_RATE)))
	if total_frames <= 0:
		return _empty_stream()

	var mix = PackedFloat32Array()
	mix.resize(total_frames)

	var attack_frames = maxi(1, int(0.008 * float(SAMPLE_RATE)))
	var release_frames = maxi(1, int(TAIL_SEC * float(SAMPLE_RATE)))

	for ev in events:
		if not ev.has("midi"):
			continue
		var start_sec = float(ev.get("beat", 0.0)) * 60.0 / bpm
		var dur_sec = float(ev.get("duration", 0.0)) * 60.0 / bpm
		if dur_sec <= 0.0:
			continue
		var start_frame = maxi(0, int(round(start_sec * float(SAMPLE_RATE))))
		if start_frame >= total_frames:
			continue
		var note_frames = maxi(1, int(round(dur_sec * float(SAMPLE_RATE))))
		var count = mini(note_frames + release_frames, total_frames - start_frame)
		if count <= 0:
			continue
		for m in ev["midi"]:
			var midi_note = int(m)
			var freq = 440.0 * pow(2.0, (float(midi_note) - 69.0) / 12.0)
			var phase_inc = TAU * freq / float(SAMPLE_RATE)
			var phase = 0.0
			for i in range(count):
				var env = SUSTAIN
				if i < attack_frames:
					env = SUSTAIN * float(i) / float(attack_frames)
				elif i >= note_frames:
					var r = float(i - note_frames) / float(release_frames)
					env = SUSTAIN * maxf(0.0, 1.0 - r)
				mix[start_frame + i] += sin(phase) * env
				phase += phase_inc

	var peak = 0.0
	for v in mix:
		var a = absf(v)
		if a > peak:
			peak = a
	if peak <= 0.0:
		return _empty_stream()

	var gain = 1.0
	if peak > PEAK:
		gain = PEAK / peak

	var data = PackedByteArray()
	data.resize(total_frames * 2)
	for i in range(total_frames):
		var value = int(round(clampf(mix[i] * gain, -1.0, 1.0) * 32767.0))
		data.encode_s16(i * 2, value)

	var stream = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	stream.data = data
	return stream
