extends RefCounted

const HelpReference = preload("res://scripts/help/help_reference.gd")

static func chapter() -> Dictionary:
	return {
		"id": "chords",
		"title": "3. Chords",
		"articles": [
			{
				"id": "chord_basics",
				"title": "What a chord is",
				"body": """A [b]chord[/b] is a combination of three or more notes perceived as a single whole. Classical and popular harmony most often uses tertian chords: notes are stacked in thirds from the lowest structural note, the [b]root[/b]. For example, C–E–G is a C major triad: root C, third E, fifth G.

A chord of three notes is called a [[triads|triad]], and one of four notes a [[sevenths|seventh chord]] (a seventh is added to the three tones). The root does not always coincide with the lowest note: if the third or fifth is in the bass, it is an [[inversions|inversion]] of the same chord. For example, C/E is C major with E in the bass.

[b]What shapes its character.[/b] The third above the root defines major or minor, the fifth creates the frame, the seventh adds tension or color, and extensions (9, 11, 13 — [[interval_compound|compound intervals]]) enrich the sound. Register and note spacing ([[voicings_register|close or open voicing]]) change the impression no less than the chord's makeup.

[b]Symbols.[/b] C is a major triad, Cm minor, Cdim diminished, Caug augmented, Csus2/Csus4 have a second/fourth instead of a third, C7 is a dominant seventh, Cmaj7 a major seventh, Cm7 a minor seventh, Cm7b5 a half-diminished seventh, Cdim7 a diminished seventh. In the app these types can be selected on the Note & Chord tab."""
			},
			{
				"id": "triads",
				"title": "The four types of triads",
				"body": "A triad consists of a root, a third and a fifth. The four main types differ in the quality of the thirds and the fifth:\n\n" + HelpReference.triad_table_text("en") + """

[b]Major (C–E–G):[/b] a major third + a minor third (C–E is M3, E–G is m3). It is often described as bright and stable. [b]Minor (C–Eb–G):[/b] a minor third + a major third (C–Eb is m3, Eb–G is M3). It is often perceived as darker and softer. [b]Diminished (C–Eb–Gb):[/b] two minor thirds, a diminished fifth; it sounds unstable and tense. [b]Augmented (C–E–G#):[/b] two major thirds, an augmented fifth; it sounds bright and ambiguous.

[b]Where they occur.[/b] In natural major and minor, diatonic triads are only major, minor and diminished. An augmented triad never occurs as a whole in natural modes, but appears in harmonic and melodic minor (for example, III+ in C harmonic minor is Eb–G–B) and in chromatic harmony. In the app the augmented chord can be selected, but among diatonic modes there is usually no full match for it — the program honestly shows partial matches.

[b]Inversions.[/b] Any triad can be inverted: [[inversions|C/E]], [[inversions|C/G]], and so on. It is the same chord with a different bass."""
			},
			{
				"id": "sus_chords",
				"title": "Sus2 and sus4: chords without a third",
				"body": """[b]Sus[/b] (suspended) is a chord in which the third is replaced by a neighboring degree. In [b]sus2[/b] the second replaces the third: C–D–G (C–D is a major second, D–G a perfect fourth). In [b]sus4[/b] the fourth replaces the third: C–F–G (C–F is a perfect fourth, F–G a major second).

Since there is no third, the chord is neither major nor minor: it sounds “open” and neutral in quality. A classic resolution is Csus4 → C (F moves to E). Sus2 is often used as a colorful substitute for a triad or as part of chords with an added second/ninth. Do not confuse sus2 with add9: in add9 the third is kept (C–E–G–D), while in sus2 it is absent (C–D–G).

[b]In modes.[/b] Sus chords fit many modes well because they do not require a third: for example, Csus4 on C fits Ionian, Dorian, Phrygian, Mixolydian and Aeolian, but not Lydian (which has F# instead of F) or Locrian (which has Gb instead of G). The app shows this in the compatibility list: “fits” means all chord notes are present in the mode, not that the chord must resolve in a particular way."""
			},
			{
				"id": "sevenths",
				"title": "Seventh chords: types and symbols",
				"body": "A seventh chord is a four-note chord made of a root, a third, a fifth and a seventh. The quality of the third, fifth and seventh determines the type:\n\n" + HelpReference.seventh_table_text("en") + """

[b]How to read the symbols.[/b] [b]Cmaj7[/b] is a major seventh chord (C–E–G–B), a soft color. [b]C7[/b] is a major triad with a minor seventh, or dominant seventh (C–E–G–Bb); in classical harmony it is usually built on degree V and pulls toward the tonic. [b]Cm7[/b] is a minor seventh chord (C–Eb–G–Bb). [b]CmMaj7[/b] is a minor-major seventh chord (C–Eb–G–B), found in harmonic/melodic minor. [b]Cm7b5[/b] is a half-diminished seventh chord (C–Eb–Gb–Bb), typical of ii° in minor and of the Locrian mode. [b]Cdim7[/b] is a diminished seventh chord (C–Eb–Gb–Bbb/A), a symmetrical chord of strong tension. [b]Caug7[/b] and [b]Caugmaj7[/b] are augmented variants (C–E–G#–Bb / C–E–G#–B), rarer and found in chromatic and jazz harmony.

[b]In the app.[/b] The chord type list includes major, minor, dim, aug, sus2, sus4, 7, maj7, m7, m7b5 and dim7. Seventh-chord inversions: [[inversions|root position, 1st, 2nd and 3rd inversion]]. In the Phrase Editor, chords are built only from triads of the active mode, so seventh chords cannot be selected there — a deliberate simplification of the first version."""
			},
			{
				"id": "inversions",
				"title": "Chord inversions",
				"body": """An [b]inversion[/b] moves the lowest note of a chord up an octave. The chord's makeup (the set of notes) does not change, but the [b]bass[/b] — the lowest note — and the order of sound change. So C/E, C/G and C are the same C major chord with a different anchor below.

[b]Triads.[/b] Root position: root in the bass (C–E–G). 1st inversion: third in the bass (E–G–C, written C/E; figured bass 6). 2nd inversion: fifth in the bass (G–C–E, written C/G; figured bass 6/4). [b]Seventh chords.[/b] Root position: root in the bass (Cmaj7: C–E–G–B; figured bass 7). 1st inversion: third in the bass (E–G–B–C; 6/5). 2nd inversion: fifth in the bass (G–B–C–E; 4/3). 3rd inversion: seventh in the bass (B–C–E–G; 4/2 or 2).

[b]Why it matters.[/b] Inversions help create smooth [[voice_leading|voice leading]] and avoid leaps: a chord with a high root can be placed lower by taking an inversion. In the app, on the Note & Chord tab, the inversion is chosen in the “Chord form” section and affects playback; in the Phrase Editor the “Chords in one octave” checkbox automatically picks inversions so that all chords lie within one octave ([[voicings_register|uniform register]]).

[b]Perception.[/b] Root position often feels grounded, while inversions feel less stable or “floating”. These are common associations: the effect depends on bass, register, rhythm and style. In modern notation an inversion is often shown with a slash: C/E, C/G, Am/C."""
			},
			{
				"id": "voicings_register",
				"title": "Voicing, register and texture",
				"body": """The same chord can be voiced in different ways. [b]Close voicing[/b] places the notes near each other (C4–E4–G4). [b]Open voicing[/b] leaves wide gaps between the notes (C3–G3–E4). [b]Texture[/b] is the way the music is presented: block chords, arpeggios, broken chords, bass + chord.

[b]Doublings and omissions.[/b] In a three-note chord on a six-string guitar or on the piano, some tones are doubled and the fifth is sometimes omitted. For a triad the most important thing is to keep the root and the third (unless it is a sus chord); the fifth can be dropped if needed. In seventh chords the third and seventh define the character, so they are usually kept.

[b]Register.[/b] Low chords (C3–E3–G3) sound dense and can become “muddy”: intervals are perceived less clearly down low. Chords around C4–B4 sound clearer; high ones sound brighter and thinner. If a chord is built upward from a high root (for example, B4–D#5–F#5), it moves into the next octave and seems higher than its neighbors. In the Phrase Editor this is solved by the “Chords in one octave” checkbox: chords are laid out within C–B of the selected octave, with [[inversions|inversions]] when needed. An even register is an arranging technique, not a theoretical requirement.

[b]Practice.[/b] Compare C major in root position, 1st and 2nd inversion, in close and open voicing. Notice how the weight and stability of the sound change."""
			},
			{
				"id": "nonchord_tones",
				"title": "Non-chord tones",
				"body": """[b]Chord tones[/b] belong to the current chord; the other melody notes are called [b]non-chord tones[/b]. They are not a mistake but a source of motion and expressiveness. The main types are:

• [b]Passing tone[/b] — fills the step between two chord tones (C → D → E over a C chord).
• [b]Neighbor tone (auxiliary)[/b] — steps aside and returns (E → F → E).
• [b]Suspension[/b] — a note of the previous chord stays in place and resolves later, often downward.
• [b]Anticipation[/b] — an early appearance of a note from the next chord.
• [b]Appoggiatura[/b] — an accented non-chord tone that moves on to a chord tone.
• [b]Pedal point[/b] — a sustained note over which chords change.

[b]How to analyze.[/b] Check whether the note matches the chord at that moment, where it moves and on which beat it falls. On a strong beat a non-chord tone is more noticeable and usually resolves to a chord tone; on a weak beat passing and neighbor tones are natural. In the app the status “stable” means the note belongs to the step's chord; “tension” means a mode note outside the chord; “outside the mode” means a chromatic note. This is an approximate hint, not a judgment of musicality."""
			}
		]
	}
