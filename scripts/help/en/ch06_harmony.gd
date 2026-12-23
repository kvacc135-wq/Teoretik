extends RefCounted

static func chapter() -> Dictionary:
	return {
		"id": "harmony",
		"title": "6. Harmony, Scale Degrees and Phrase",
		"articles": [
			{
				"id": "harmonic_functions",
				"title": "Functions of scale degrees: T, S, D",
				"body": """In classical harmony chords are grouped into three functions: [b]tonic (T)[/b] — stable support, [b]subdominant (S)[/b] — motion and preparation, [b]dominant (D)[/b] — tension and pull toward the tonic. In major: T is I (and partly VI, III), S is IV (and II), D is V (and VII). In minor: T is i (and VI, III), S is iv (and II), D is V/vii° (in harmonic minor V is major; in natural minor v is minor, so the pull is gentler).

[b]Typical logic.[/b] The turn T–S–D–T is the basis of the classical cadence ([[cadences|cadences]]): leaving the anchor, building tension, returning. T–D–T, T–S–T, D–T, the deceptive D–VI and others are also possible. Functions are not prohibitions: the same chord can play different roles depending on context (for example, VI after V is deceptive, while before V it prepares like a subdominant).

[b]In modes and contemporary music.[/b] Modal music often relies not on T–S–D but on characteristic turns: bVII–I in Mixolydian, bII–I in Phrygian, bVI–bVII–i in Aeolian, IV–I in Dorian. In jazz, functions remain but are complicated by secondary dominants and substitutions ([[substitutions|chord substitutions]]). In the app, the roles of scale degrees (“stable”, “motion”, “tension”, “color”) depend on the actual triad and mode — these are hints, not rigid rules."""
			},
			{
				"id": "diatonic_chords",
				"title": "Diatonic chords and figured notation",
				"body": """[b]Diatonic chords[/b] are built only from notes of the mode: a triad on degree i uses notes i, i+2, i+4 (skipping one each time), and a seventh chord adds i+6. In C Ionian the triads are: I C, ii Dm, iii Em, IV F, V G, vi Am, vii° Bdim; seventh chords: Imaj7 Cmaj7, ii7 Dm7, iii7 Em7, IVmaj7 Fmaj7, V7 G7, vi7 Am7, vii7b5 Bm7b5. In A natural minor: i Am, ii° Bdim, III C, iv Dm, v Em, VI F, VII G.

[b]Figured notation.[/b] Roman numerals show the degree; uppercase letters mean major and augmented triads, lowercase mean minor and diminished. The sign ° means a diminished triad, + an augmented one. Seventh chords are labeled 7 (if the quality is obvious) or specified: Imaj7, ii7, V7, viiø7 (half-diminished). Inversions are shown with numbers: I6, I64, V65, V43, V42 (or V2).

[b]In modes.[/b] The set of diatonic chords depends on the mode: Dorian has a major IV and a minor v; Lydian has a major II and a diminished #iv°; Mixolydian has a minor v and a major bVII; Locrian has a diminished i°. In the app the degrees table shows a triad and a seventh chord for the active mode; Phrase Editor chords are triads on the degrees.

[b]Why it matters.[/b] Figured notation lets you move a progression to another key: II–V–I in C is Dm7–G7–Cmaj7, in Eb it is Fm7–Bb7–Ebmaj7. It also shows functions and makes analysis easier ([[harmonic_functions|functions of scale degrees]])."""
			},
			{
				"id": "cadences",
				"title": "Cadences and endings",
				"body": """A [b]cadence[/b] is a closing turn that creates a sense of stopping, questioning or completion. The main types are:

• [b]Authentic (V–I):[/b] a strong ending through the dominant. A [b]perfect authentic cadence[/b] has both chords in root position and the melody arriving on the tonic on a strong beat; otherwise the cadence is imperfect.
• [b]Plagal (IV–I):[/b] a soft ending without dominant tension.
• [b]Half cadence:[/b] the phrase ends on V (or another unstable chord), creating expectation of continuation.
• [b]Deceptive turn (V–vi):[/b] the dominant resolves not to the tonic but to VI; typical of minor (V–VI) and major (V–vi).
• [b]ii–V–I:[/b] the classic extended cadence; in jazz, the basis of most turns.
• [b]Modal endings:[/b] bVII–I (Mixolydian, Aeolian, Dorian), bII–I (Phrygian), bVI–bVII–i (Aeolian), IV–i (Dorian). They are gentler than the classical V–I and often have no leading tone.

[b]Resolution.[/b] In V7 the third (leading tone) usually moves up to the tonic, and the seventh moves down (to the third of the tonic); this creates a strong pull. In minor, degree VII is raised for a major V ([[harmonic_melodic_minor|harmonic minor]]). Modal turns may have no leading tone at all — hence their “open”, less functional sound.

[b]In the app.[/b] The Degrees tab offers three typical endings for the selected mode with an explanation of why they work. These are hints, not the only possible options: the effect depends on rhythm, register, melody and style."""
			},
			{
				"id": "voice_leading",
				"title": "Voice leading",
				"body": """[b]Voice leading[/b] is the motion of individual voices (notes) from chord to chord. Good voice leading makes chord changes smooth and understandable. The main principles are:

• Keep [b]common tones[/b]: if a note belongs to both chords, leave it in place.
• Move the other voices by the [b]smallest distances[/b]: steps or small leaps.
• In classical harmony the [b]leading tone[/b] (degree VII) resolves upward to the tonic, and the [b]seventh[/b] of a dominant seventh resolves downward.
• Avoid [b]parallel fifths and octaves[/b] between the same voices in classical four-part writing; this is a style rule, not an absolute ban (parallel fifths are common in rock and jazz).
• Watch the [b]register[/b]: do not leave a large gap between voices without reason, and do not move all voices too high or too low.

[b]Inversions and register.[/b] If a chord's root is high, the chord in root position jumps upward; an [[inversions|inversion]] or moving some notes down helps keep an even register. In the Phrase Editor the “Chords in one octave” checkbox automatically lays chords out within C–B of the selected octave by choosing inversions ([[voicings_register|voicing and register]]).

[b]Styles.[/b] Classical harmony values smoothness and resolution of dissonances; jazz also values smooth motion and “beautiful” alterations; in rock and pop, rhythm and texture are often more important than strict rules. Listen to where the voices move, not only to which chords appear in the grid."""
			},
			{
				"id": "secondary_dominants",
				"title": "Secondary dominants and tonicization",
				"body": """A [b]secondary dominant[/b] is a dominant seventh chord (or triad) that leads not to the main tonic but to another degree of the mode. It is written V/x, where x is the target degree. In C major: V/V = D7 (D–F#–A–C) → G; V/ii = A7 → Dm; V/iii = B7 (B–D#–F#–A) → Em; V/IV = C7 (C–E–G–Bb) → F; V/vi = E7 → Am. Secondary dominants add chromatic notes (F#, C#, D#, Bb) that are not in natural C major.

[b]Secondary leading-tone chords.[/b] Instead of V/x one can use a diminished triad or half-diminished seventh chord a semitone below the target: vii°/V = F#dim (F#–A–C) → G; vii°/ii = C#dim → Dm; vii°/vi = G#dim → Am. Secondary dominants are especially common in minor and in jazz.

[b]Tonicization.[/b] This is temporary emphasis on a degree as a “local tonic”: for example, D7 → G → C temporarily makes G a center but then returns to C. If the new center is established for long enough and confirmed by a cadence, it is called [[modulations|modulation]]. Secondary dominants are an important step from simple diatonicism to chromatic harmony and jazz."""
			},
			{
				"id": "borrowed_chords",
				"title": "Borrowed chords and alteration",
				"body": """[b]Modal mixture[/b] is using chords from a parallel mode. In major, chords from the parallel minor are often borrowed: iv (Fm in C), bVI (Ab), bVII (Bb), bIII (Eb), and also bII. For example, in C major: C → Fm → C (major with a minor subdominant), C → Ab → Bb → C (an Aeolian turn). In minor, by contrast, one borrows major I (the Picardy third — a major tonic at the end), major IV, and so on.

The [b]Neapolitan chord (bII)[/b] is a major triad on the lowered second degree: in C it is Db–F–Ab. It is often used in first inversion (bII6: F–Ab–Db) and resolves to V (G), giving a semitone motion in the bass. It is characteristic of minor and increases tension before the dominant.

[b]Augmented sixth chords[/b] are chords with an augmented sixth (in C: Ab–F#) that resolve to V. The main types are Italian (Ab–C–F#), French (Ab–C–D–F#) and German (Ab–C–Eb–F#). In resolution the augmented sixth expands to an octave (Ab–F# → G–G). This is a classical device; jazz and pop analogues are altered dominants and tritone substitutions.

[b]Meaning.[/b] Borrowed chords enrich harmony without requiring a full modulation. They change color and tension but require attention to voice leading and melody ([[voice_leading|voice leading]])."""
			},
			{
				"id": "modulations",
				"title": "Modulations",
				"body": """[b]Modulation[/b] is a move to a new key with the new center established. Unlike [[secondary_dominants|tonicization]], the new center is retained long enough and confirmed by a cadence ([[cadences|cadence]]).

The main methods are: [b]through a common chord[/b] (a pivot chord belongs to both keys; for example, C major → G major via Am or Em); [b]through the dominant of the new key[/b] (secondary dominant D7 → G); [b]through a common note or melodic move[/b]; [b]abrupt (direct) modulation[/b] — a chord of the new key follows immediately after a chord of the old key; [b]sequential[/b] — repeating a turn at a different pitch level.

[b]Where to modulate.[/b] On the [[circle_of_fifths|circle of fifths]], the nearest keys (one accidental to the right or left) sound smoothest: from C major it is easy to move to G, F, Am, Em, Dm. Distant keys give contrast but need preparation. Relative and parallel keys ([[parallel_relative|relative and parallel keys]]) are a common choice for changing the mood.

[b]Practice.[/b] In a short phrase (for example, in the app's editor) tonicization or a single deviation is often enough; a full modulation needs time and confirmation. Listen for whether the listener senses a new “home”, not merely an unfamiliar chord."""
			},
			{
				"id": "substitutions",
				"title": "Chord substitutions",
				"body": """[b]Diatonic substitution[/b] is replacing a chord with another chord of the same function: I can be replaced by vi or iii, IV by ii, V by vii°. For example, instead of C–F–G–C you can play C–Dm–G–C or Am–F–G–C. How far the substitution goes depends on context and melody.

[b]Tritone substitution[/b] is a jazz device: a dominant seventh V7 is replaced by a dominant seventh a semitone above (bII7). In C major G7 (G–B–D–F) is replaced by Db7 (Db–F–Ab–Cb/B). They share the tritone (B–F / Cb–F) and resolve to C; the bass moves down a semitone (Db→C). The substitution changes the color but keeps the tension function.

[b]Circle-of-fifths chains[/b] are chord motion down by fifths (or up by fourths): vi–ii–V–I, III–VI–II–V–I. In jazz this is the basis of improvisation and harmonic sequences. [b]Modal exchange[/b] ([[borrowed_chords|borrowed chords]]) and [b]secondary dominants[/b] ([[secondary_dominants|secondary dominants]]) also expand the set of substitutions.

[b]Careful.[/b] Substitutions are a stylistic tool (jazz, pop, academic music), not a universal rule. Check the melody: melody notes must combine with the new chord or work as meaningful non-chord tones. In the app the Phrase Editor does not make substitutions automatically: it is a space for experimentation."""
			},
			{
				"id": "phrase_melody",
				"title": "Melody, motif and phrase",
				"body": """A [b]motif[/b] is a short recognizable idea (2–5 notes). A [b]phrase[/b] is a larger completed idea, often 2–4 bars; a [b]sentence[/b] and a [b]period[/b] are forms made of several phrases, where the first phrase can sound like a question and the second like an answer (antecedent and consequent).

[b]Shape.[/b] A melody is memorable when it has a clear contour: a rise to a climax and a fall, repeated motifs, a balance of steps and leaps. A long ascent without return is tiring, as are endless leaps. Rhythm and rests matter no less than pitches.

[b]Melody and chords.[/b] Chord tones naturally fall on strong beats; non-chord tones ([[nonchord_tones|passing tones, neighbor tones, suspensions]]) create motion and tension. In the app, step statuses show: “stable” — the note belongs to the step's chord, “tension” — a mode note outside the chord, “outside the mode” — a chromatic note. This is an approximate theory hint: it does not account for rhythm, durations and context.

[b]How to build a phrase in the app.[/b] 1) Choose a tonic, chord and mode. 2) On the Degrees tab, look at the chords of the degrees and ending options. 3) In the Phrase Editor, build 4–8 steps: chords and melody. 4) Turn on “Loop” and listen to where the melody is stable and where it is tense. 5) Open “Tablature” and play it on guitar. 6) Change one note or chord at a time — the effect is easier to hear that way."""
			}
		]
	}
