extends RefCounted

static func chapter() -> Dictionary:
	return {
		"id": "start",
		"title": "1. Getting Started and Sound Basics",
		"articles": [
			{
				"id": "help_guide",
				"title": "How this Help section is organized",
				"body": """This Help section consists of chapters that are convenient to follow in order: sound and notes, intervals, chords, modes and keys, the circle of fifths, harmony and phrase, rhythm, guitar and practice. Links appear inside the text: they look like ordinary text, change color on hover, and open the relevant article when clicked.

[b]Notation.[/b] Notes are written with the letters C, D, E, F, G, A, B. The symbol # raises a note by a semitone (sharp), and b lowers it by a semitone (flat). Octaves are indicated by a number: C4 is middle C, A4 is the A above middle C (440 Hz). The spelling C–E–G means the notes C, E, G; C4–E4–G4 specifies the octave.

[b]Hints, not dogma.[/b] In theory, much depends on style and context. Phrases such as “often sounds bright”, “usually pulls toward the tonic” or “a common association” describe habitual perception, not a law. Where a rule applies only in a particular tradition, this is stated: “in classical harmony”, “in jazz practice”.

[b]Where to start.[/b] If you are a beginner, go through the chapters in order. If you need to understand a term from the app quickly, follow the links. Core topics: [[sound_pitch|sound, semitone and tone]], [[notes_octaves|notes and octaves]], [[interval_basics|intervals]], [[chord_basics|chords]], [[mode_scale_key|mode, scale and key]], [[circle_of_fifths|circle of fifths]]."""
			},
			{
				"id": "sound_pitch",
				"title": "Sound, pitch, semitone and tone",
				"body": """A musical sound is an air vibration at a certain frequency. The frequency of vibration is perceived as [b]pitch[/b]: the faster the vibration, the higher the sound. By the modern standard, the note A4 has a frequency of 440 Hz; an octave higher is 880 Hz, and an octave lower is 220 Hz.

Besides pitch, a sound has [b]timbre[/b] (color depending on overtones and the instrument), loudness and duration. That is why the same note sounds different on a piano, a guitar and a synthesizer even though its pitch is the same.

[b]Semitone and tone.[/b] The smallest distance between adjacent piano keys (including the black keys) is a [[accidentals_enharmonic|semitone]]. Two semitones make a [b]tone[/b]. The whole octave is divided into 12 semitones; this is called 12-tone equal temperament (12-TET). In it all semitones are equal, and an octave is an exact doubling of frequency.

[b]Diatonic and chromatic.[/b] The seven basic notes (C, D, E, F, G, A, B) form the [[chromatic_diatonic|diatonic]] series. The five intermediate sounds (the black keys) add chromatic semitones. More in the article [[chromatic_diatonic|chromatic and diatonic]], and how pitches are written is covered in [[notes_octaves|notes and octaves]]."""
			},
			{
				"id": "notes_octaves",
				"title": "Notes, letter names and octaves",
				"body": """The European tradition uses seven basic notes: C (do), D (re), E (mi), F (fa), G (sol), A (la), B (si). The distance between neighboring basic notes is not the same: between E–F and B–C it is a semitone, between the others it is a tone. That is why a complete chromatic series needs [[accidentals_enharmonic|sharps and flats]].

[b]Octaves.[/b] An octave is the distance between a note and its copy above or below (a doubling of frequency). In scientific notation the octave is indicated by a number: C4 is middle C (the middle of the piano keyboard, MIDI 60), C3 is one octave below middle C, C5 is one octave above. The app uses octaves 3–5: 3 is low (C3–B3), 4 is middle (C4–B4), 5 is high (C5–B5). For guitar, standard tuning is written E2–A2–D3–G3–B3–E4 (from string 6 to string 1).

[b]Letter chord notation.[/b] A capital letter without suffixes is a major chord (C is C major); with m it is minor (Cm), with 7 it is a dominant seventh (C7), maj7 is a major seventh chord, m7 is a minor seventh chord, dim is diminished, aug is augmented. More: [[chord_basics|chords]] and [[sevenths|seventh chords]].

[b]Important.[/b] The same pitch can have different names: C# and Db are the same key. Such names are called enharmonic; more in [[accidentals_enharmonic|sharps, flats and enharmonic spelling]]."""
			},
			{
				"id": "accidentals_enharmonic",
				"title": "Sharps, flats, naturals and enharmonic spelling",
				"body": """A [b]sharp (#)[/b] raises a note by a semitone: C# is C sharp. A [b]flat (b)[/b] lowers it by a semitone: Db is D flat. A [b]natural[/b] cancels a previous raising or lowering. A double sharp (##) raises by a whole tone, and a double flat (bb) lowers by a whole tone; they are rarely needed in this Help, but occur in interval and chord theory.

[b]Enharmonic spelling[/b] is a match in pitch with different notation: C# = Db, D# = Eb, F# = Gb, G# = Ab, A# = Bb, and also E# = F, B# = C, Cb = B, Fb = E. On the keyboard these are the same key, but in notation and theory they are different degrees. The choice of spelling depends on the key and meaning: in D major it is F#, not Gb; in D-flat major it is Db, not C#.

[b]Why it matters.[/b] The spelling determines the name of an [[interval_basics|interval]]: C–Gb is a diminished fifth, while C–F# is an augmented fourth, even though both pairs sound identical (6 semitones, a [[interval_tritone|tritone]]). In the app, for simplicity, notes are shown in sharp or flat spelling according to the selector; intervals and chords are still calculated by their meaning.

[b]Key signatures.[/b] At the start of a staff, sharps or flats specify the key and apply to all matching notes until the end of the piece or until canceled. The order of sharps is F–C–G–D–A–E–B; the order of flats is reversed: B–E–A–D–G–C–F. More: [[circle_of_fifths|circle of fifths]]."""
			},
			{
				"id": "chromatic_diatonic",
				"title": "Chromatic and diatonic",
				"body": """The [b]chromatic series[/b] is all 12 sounds of the octave in order, each a semitone from its neighbor: C, C#, D, D#, E, F, F#, G, G#, A, A#, B. Chromaticism uses intermediate degrees and often creates tension, color or motion.

[b]Diatonic[/b] is a system of seven degrees arranged in the pattern “tone–tone–semitone–tone–tone–tone–semitone” (natural major) or another seven-step mode formula. Diatonic notes are those that belong to the selected mode. Diatonic intervals and chords are built only from those notes, without extra alterations.

[b]Seven modes from the white keys.[/b] Playing only the white keys starting from different notes produces seven [[modes_overview|diatonic modes]]: from C, Ionian; from D, Dorian; from E, Phrygian; from F, Lydian; from G, Mixolydian; from A, Aeolian; from B, Locrian. The set of notes is the same, but the tonic and the order of intervals differ, so the sound is perceived differently. This is the key idea: [[mode_scale_key|tonic and tonal center]] matter no less than the set of notes.

[b]Chromatic elements in music.[/b] Chromaticism appears as passing notes, chord alterations, [[borrowed_chords|borrowed chords]], [[secondary_dominants|secondary dominants]], modulations and jazz extensions. Strict diatonicism has none of these, but real music commonly does. In the app, the first version works with diatonic modes and 12 notes; chromatic notes are shown as “outside the mode”."""
			}
		]
	}
