extends RefCounted

const HelpReference = preload("res://scripts/help/help_reference.gd")

static func chapter() -> Dictionary:
	return {
		"id": "modes",
		"title": "4. Modes, Scales and Keys",
		"articles": [
			{
				"id": "mode_scale_key",
				"title": "Mode, scale and key",
				"body": """Everyday speech often confuses these words, but in theory they have different shades of meaning. A [b]scale[/b] is an ordered sequence of notes upward from a tonic (for example, C–D–E–F–G–A–B). A [b]mode[/b] is a system of pitch relationships with a main anchor, the tonic, and characteristic tendencies: not only the notes matter, but also which note feels like “home”. A [b]key[/b] is a specific pitch position of a mode: tonic + mode (C major, A minor, C Dorian).

The [b]tonic[/b] is the main note, the “reference point”. The same set of notes can sound different depending on the tonic: the white keys from C give the Ionian mode, from D the [[mode_dorian|Dorian mode]], from E the [[mode_phrygian|Phrygian mode]], and so on. This is the key idea for understanding [[modes_overview|modes]].

[b]Stability and tendency.[/b] The tonic and chords containing it (especially the triad on degree I) are usually perceived as stable; other degrees create motion or tension and seek resolution. This is not a rigid law: in modal music the center can be less explicit, and in contemporary music it can be deliberately blurred. In the app, the role of a degree depends on the selected mode and chord ([[harmonic_functions|functions of scale degrees]]).

[b]Three questions for analysis.[/b] 1) Which notes are used? 2) Which note or chord sounds like the anchor? 3) Which intervals and degrees create the character? The answers matter more than the simple name of the scale."""
			},
			{
				"id": "scale_degrees",
				"title": "Scale degrees and their names",
				"body": """Scale degrees are numbered with Roman numerals from the tonic: I — tonic, II — supertonic, III — mediant, IV — subdominant, V — dominant, VI — submediant, VII — leading tone. Sometimes degrees III and VI are called the upper and lower mediant respectively. In minor, degree VII can be natural (b7) or raised (leading tone).

[b]Stable and unstable.[/b] In major and natural minor, degrees I, III and V (tonic, mediant, dominant) are the most stable; II, IV, VI and VII create motion and tendency. The leading tone (VII a semitone below the tonic) pulls upward to the tonic, and IV moves down to III (in major) or to III/II depending on the mode. These tendencies are the basis of classical harmony; in modes and jazz they manifest differently.

[b]Degrees in chords.[/b] A chord on degree I is called tonic, on IV subdominant, on V dominant; chords on II, III, VI and VII are secondary/mediant chords. In the app, on the Degrees tab, each degree shows a triad and a seventh chord, and the role (“stable”, “motion”, “tension”, “color”) depends on the actual quality of the chord in the selected mode.

[b]Formula notation.[/b] A mode formula such as “1 2 b3 4 5 6 b7” shows each degree's distance from the tonic in semitones relative to the major scale: b3 is a minor third, #4 an augmented fourth, b7 a minor seventh."""
			},
			{
				"id": "major_minor",
				"title": "Major and natural minor",
				"body": """[b]Natural major[/b] (the Ionian mode) is built on the pattern: tone–tone–semitone–tone–tone–tone–semitone. From C: C–D–E–F–G–A–B. Degree formula: 1 2 3 4 5 6 7. The main triads are major on degrees I, IV and V; minor on II, III and VI; diminished on VII.

[b]Natural minor[/b] (the Aeolian mode) has the pattern: tone–semitone–tone–tone–semitone–tone–tone. From A: A–B–C–D–E–F–G. From C: C–D–Eb–F–G–Ab–Bb. Formula: 1 2 b3 4 5 b6 b7. The main triads are minor on I, IV and V; major on III, VI and VII; diminished on II.

[b]Relative keys.[/b] C major (C–D–E–F–G–A–B) and A minor (A–B–C–D–E–F–G) use the same notes and the same key signature. They are called [[parallel_relative|relative]] keys; their tonics are different (C and A). So the set of notes alone does not yet determine the mode: the center matters.

[b]Parallel keys.[/b] C major and C minor share the tonic C but have different thirds (E and Eb), so they are different modes with different characters ([[parallel_relative|parallel keys]]). Minor also has [[harmonic_melodic_minor|harmonic and melodic]] forms, in which degrees VI and VII change."""
			},
			{
				"id": "harmonic_melodic_minor",
				"title": "Harmonic and melodic minor",
				"body": """[b]Harmonic minor[/b] is natural minor with a raised degree VII (1 2 b3 4 5 b6 7). In C: C–D–Eb–F–G–Ab–B. The raised seventh creates a sharp leading tone and an augmented second between b6 and 7 (Ab–B). Harmonic minor is often used for the dominant: it contains a major triad V (G–B–D) and a diminished vii° (B–D–F). The triad on III becomes augmented (Eb–G–B).

[b]Melodic minor[/b] raises degrees VI and VII when ascending (1 2 b3 4 5 6 7): C–D–Eb–F–G–A–B. When descending it usually returns to natural minor (b7, b6). The raised VI and VII smooth out the augmented second and give smooth motion toward the tonic. In harmony, melodic minor yields major IV (F–A–C), major V (G–B–D) and minor ii (D–F–A), as well as augmented III+ (Eb–G–B).

[b]Use.[/b] Harmonic and melodic minor are the foundation of classical minor harmony (V7, vii°, diminished seventh chords). In jazz, melodic minor is used as a mode in its own right and as the basis of seven modes ([[melodic_minor_modes|modes of melodic minor]]). The app's first version does not include these forms as separate modes; they appear in articles as extensions."""
			},
			{
				"id": "modes_overview",
				"title": "The seven diatonic modes: overview",
				"body": "The seven diatonic modes are obtained from one scale (for example, the white keys) by treating different degrees as the tonic. They share the same set of notes but have different intervals from the tonic and different characteristic degrees:\n\n" + HelpReference.modes_table_text("en") + """

[b]How to read the table.[/b] Formulas are given relative to the major scale on the same tonic: b3 is a lowered third, #4 a raised fourth, b7 a lowered seventh. For example, C Dorian = C–D–Eb–F–G–A–Bb. Compare: C Ionian = C–D–E–F–G–A–B; the difference is b3 and b7.

[b]One set, different modes.[/b] The white keys from C (Ionian) match in notes the white keys from D (Dorian), E (Phrygian), F (Lydian), G (Mixolydian), A (Aeolian) and B (Locrian). This is not “the same music”: the tonic and tonal center change the perception ([[mode_scale_key|mode, scale and key]]).

[b]How to choose.[/b] In the app, on the Scales & Modes tab, the modes on the selected note are compared with the chord: “fits” means all chord tones belong to the mode. Characteristic degrees (b3, #4, b7, b2 and so on) show how the options differ. Mood descriptions are common associations, not rules."""
			},
			{
				"id": "mode_ionian",
				"title": "Ionian mode (natural major)",
				"body": """Formula: 1 2 3 4 5 6 7. From C: C–D–E–F–G–A–B. The Ionian mode is natural major; its characteristic “starting point” is the major triad on I and the semitone between VII (B) and I (C).

Diatonic triads of C Ionian: C, Dm, Em, F, G, Am, Bdim. Seventh chords: Cmaj7, Dm7, Em7, Fmaj7, G7, Am7, Bm7b5. Functions: I is tonic, IV subdominant, V dominant ([[harmonic_functions|T/S/D]]); V7 (G7) contains the tritone B–F and pulls toward C.

[b]Sound.[/b] It is often described as bright, stable, “at home”. This is an association, not a property: Ionian can sound neutral or ceremonial depending on tempo, texture and context. Ionian is the basic reference point for the other modes on the same tonic: Lydian differs by #4, Mixolydian by b7."""
			},
			{
				"id": "mode_dorian",
				"title": "Dorian mode",
				"body": """Formula: 1 2 b3 4 5 6 b7. From C: C–D–Eb–F–G–A–Bb. The difference from Aeolian (natural minor) is the raised sixth degree (natural 6); the difference from Ionian is b3 and b7.

Dorian is a minor mode with a “major” sixth. In C Dorian the diatonic triads are: Cm, Dm, Eb, F, Gm, Adim, Bb; seventh chords: Cm7, Dm7, Ebmaj7, F7, Gm7, Am7b5, Bbmaj7. Characteristic chords: i (Cm), IV (F), bVII (Bb), ii (Dm). The turn IV–i or bVII–i sounds mellow, without a sharp leading tone; F7 → Cm gives a Dorian color.

[b]Sound.[/b] It is often described as a mellow, slightly “bright” minor with a folk or jazz flavor. This is a common association. Dorian is often used in melodies over minor chords (m7) and in improvisation over ii–V."""
			},
			{
				"id": "mode_phrygian",
				"title": "Phrygian mode",
				"body": """Formula: 1 b2 b3 4 5 b6 b7. From C: C–Db–Eb–F–G–Ab–Bb. The main characteristic degree is the lowered second (b2, Db): it creates a semitone pull downward to the tonic.

Diatonic triads of C Phrygian: Cm, Db, Ebm, Fm, Gdim, Ab, Bbm. Seventh chords: Cm7, Dbmaj7, Eb7, Fm7, Gm7b5, Abmaj7, Bbm7. A characteristic turn is bII → i (Db → Cm), the “Phrygian cadence”; also bVII → i (Bbm → Cm) and iv → i. Note that degree V here is diminished (Gdim), not a major dominant, so natural Phrygian has no classical V7 → i.

[b]Sound.[/b] It is often described as dark, tense, “Spanish” or “Eastern” (because of b2). This is an association and a cultural reference, not an objective property. Phrygian works well over a static tonic and in turns with bII."""
			},
			{
				"id": "mode_lydian",
				"title": "Lydian mode",
				"body": """Formula: 1 2 3 #4 5 6 7. From C: C–D–E–F#–G–A–B. The difference from Ionian is the raised fourth degree (#4, F#). Because of it, the chord on degree II becomes major (D–F#–A), and the chord on IV becomes diminished (F#–A–C).

Diatonic triads of C Lydian: C, D, Em, F#dim, G, Am, Bm. Seventh chords: Cmaj7, D7, Em7, F#m7b5, Gmaj7, Am7, Bm7. Characteristic turns: I–II (C–D), II–I, V–I; #4 is often used as a color note over a major chord (C–E–G–F#). Lydian is often described as “major with a raised fourth”.

[b]Sound.[/b] It is often described as bright, “floating”, dreamy, “cosmic”. This is a common association. In the app, note: Csus4 does not fit Lydian because it has F# instead of F, while C major does fit (E and G are in the mode)."""
			},
			{
				"id": "mode_mixolydian",
				"title": "Mixolydian mode",
				"body": """Formula: 1 2 3 4 5 6 b7. From C: C–D–E–F–G–A–Bb. The difference from Ionian is the lowered seventh degree (b7, Bb). Because of it, degree V becomes minor (Gm), and degree VII becomes major (Bb).

Diatonic triads of C Mixolydian: C, Dm, Edim, F, Gm, Am, Bb. Seventh chords: C7, Dm7, Em7b5, Fmaj7, Gm7, Am7, Bbmaj7. Characteristic turns: I–bVII–I (C–Bb–C), IV–I, bVII–IV; I7 (C7) is the tonic's “own” seventh chord, not only a dominant. Natural Mixolydian has no strong classical V7–I: V is minor (Gm).

[b]Sound.[/b] It is often described as warm, “rocky”, bluesy, with a gentler pull to the tonic. This is a common association; in rock and blues, Mixolydian is often the basis of playing over I7–IV7–V7. In the app the chord C7 fits Mixolydian specifically (and some other modes with Bb and E)."""
			},
			{
				"id": "mode_aeolian",
				"title": "Aeolian mode (natural minor)",
				"body": """Formula: 1 2 b3 4 5 b6 b7. From C: C–D–Eb–F–G–Ab–Bb. Aeolian is natural minor; its characteristic degrees are b3, b6 and b7.

Diatonic triads of C Aeolian: Cm, Ddim, Eb, Fm, Gm, Ab, Bb. Seventh chords: Cm7, Dm7b5, Ebmaj7, Fm7, Gm7, Abmaj7, Bb7. Functions: i is tonic, iv subdominant, v a minor dominant (without a sharp leading tone), VII and VI characteristic major degrees. Turns: bVI–bVII–i (Ab–Bb–Cm), bVII–i (Bb–Cm), iv–i (Fm–Cm); v–i sounds mellow. For a strong dominant in classical minor, degree VII is raised ([[harmonic_melodic_minor|harmonic minor]]), giving G–B–D → Cm.

[b]Sound.[/b] It is often described as dark, sad, stably minor. This is an association; Aeolian is the basis for comparison with Dorian (which has natural 6) and Phrygian (which has b2)."""
			},
			{
				"id": "mode_locrian",
				"title": "Locrian mode",
				"body": """Formula: 1 b2 b3 4 b5 b6 b7. From C: C–Db–Eb–F–Gb–Ab–Bb. The difference from Aeolian is the lowered fifth degree (b5, Gb), so the tonic triad becomes diminished (Cdim: C–Eb–Gb).

Diatonic triads of C Locrian: Cdim, Db, Ebm, Fm, Gb, Ab, Bbm. Seventh chords: Cm7b5, Dbmaj7, Ebm7, Fm7, Gbmaj7, Ab7, Bbm7. Degree V here is major on b5 (Gb–Bb–Db), but it is not a dominant: it does not create a classical pull to Cdim. There is little stable tonic in the usual sense; turns bII–i (Db–Cdim), bVII–i (Bbm–Cdim), iv–i (Fm–Cdim) sound tentative and are often used as color.

[b]Sound.[/b] It is often described as the most unstable, anxious, “hanging” mode. This is an association. In jazz, Locrian (usually with a natural 2, i.e. half-diminished) is used over m7b5; in the app the chord Cm7b5 fits Locrian on C. In its full form Locrian is rarely a harmonic foundation; more often it is a mode for melody or improvisation."""
			},
			{
				"id": "parallel_relative",
				"title": "Relative and parallel keys",
				"body": """[b]Relative keys[/b] are major and minor with the same key signature and the same set of notes but different tonics. For example, C major (C–D–E–F–G–A–B) and A minor (A–B–C–D–E–F–G): the relative minor of C major is A minor; the relative major of A minor is C major. The tonic of the relative minor lies a minor third (3 semitones) below the major tonic.

[b]Parallel keys[/b] are major and minor with the same tonic but different signatures: C major (no accidentals) and C minor (three flats: Bb, Eb, Ab). They are further apart in sound but share a center; moving between them is a common technique ([[borrowed_chords|borrowing chords]] from the parallel minor).

[b]How to use it.[/b] Relative keys make modulation easy: common chords (for example, Am, C, Em in C major/A minor) allow the center to shift smoothly. Parallel keys provide a contrast of light and shadow while keeping the tonic. In the [[circle_of_fifths|circle of fifths]], relative keys are written in the same cell: C / Am, G / Em, and so on."""
			},
			{
				"id": "pentatonic_blues",
				"title": "Pentatonic and the blues scale",
				"body": """A [b]pentatonic scale[/b] is a five-note scale with no semitones. Major pentatonic: 1 2 3 5 6 (from C: C–D–E–G–A). Minor pentatonic: 1 b3 4 5 b7 (from A: A–C–D–E–G; from C: C–Eb–F–G–Bb). Minor and major pentatonic are relative sets (A minor pentatonic = C major pentatonic) with different tonics.

The [b]blues scale[/b] is minor pentatonic with an added lowered fifth (the blue note): 1 b3 4 b5 5 b7 (from A: A–C–D–Eb–E–G). The lowered fifth (Eb in A) sounds like a “bluesy” note between IV and V; it is used as a passing and color note, not as a required degree.

[b]Use.[/b] Pentatonic is convenient for melodies and improvisation: it has no semitones, so it sits easily over many chords. Minor pentatonic on the tonic works well over minor chords and blues; major pentatonic over major chords. The blues scale is common in blues, rock and jazz. These modes are not in the app's diatonic list, but you can play them “over” selected chords while watching the “tension/outside the mode” statuses."""
			},
			{
				"id": "symmetric_scales",
				"title": "Symmetric modes: whole-tone, diminished, chromatic",
				"body": """The [b]whole-tone mode[/b] consists only of major seconds: 1 2 3 #4 #5 b7 (from C: C–D–E–F#–G#–A#). All intervals are equal to a whole tone, so the mode sounds “without a center”; it is used for colorful passages and altered dominants.

The [b]diminished mode[/b] alternates semitone and tone. Half-whole (semitone–tone): 1 b2 b3 3 #4 5 6 b7 — often used over a dominant seventh (C7). Whole-half (tone–semitone): 1 2 b3 4 b5 b6 6 7 — over a diminished seventh (Cdim7). Because of the symmetry the mode repeats every 3 semitones.

The [b]chromatic mode[/b] is all 12 semitones in a row. It is not a mode with a tonic in the usual sense but a full set of pitches; it is used as a source of passing notes, sequences and chromatic lines.

[b]Careful.[/b] The names and areas of application of symmetric modes depend on tradition (jazz, academic music). The app's first version does not include them; this article gives a guide for further study."""
			},
			{
				"id": "melodic_minor_modes",
				"title": "Modes of melodic minor",
				"body": """Melodic minor (1 2 b3 4 5 6 7) is the basis of seven modes popular in jazz. Each is obtained by treating the next degree of melodic minor as the tonic:

• Melodic minor (Ionian b3): 1 2 b3 4 5 6 7 — minor with major 6 and 7.
• Dorian b2 (Phrygian #6): 1 b2 b3 4 5 6 b7 — minor with b2 and natural 6.
• Lydian augmented (Lydian #5): 1 2 3 #4 #5 6 7 — major with #4 and #5.
• Lydian dominant (Lydian b7): 1 2 3 #4 5 6 b7 — major with #4 and b7; used over a dominant seventh.
• Mixolydian b6 (Aeolian dominant): 1 2 3 4 5 b6 b7 — major with b6.
• Locrian with natural 2 (half-diminished): 1 2 b3 4 b5 b6 b7 — used over m7b5.
• Altered (Super Locrian): 1 b2 b3 b4 b5 b6 b7 (enharmonically 1 b2 #2 3 #4 #5 b7) — the most altered dominant mode.

[b]How to use them.[/b] These are practical modes for improvising over chords: for example, Lydian dominant over 7 with #11, and altered over 7 with alterations ([[chord_scale|chord–scale correspondence]]). The spelling “b4” in the altered mode is enharmonically the same as a major third (3), so practical usage adopts a convenient spelling. These modes are not in the app; the article is for broadening your horizons."""
			},
			{
				"id": "chord_scale",
				"title": "Chord–scale correspondence",
				"body": """Jazz and modern improvisation commonly associate a chord with a scale from which a melody can be built. This is a practical convention, not the only correct rule: one chord allows several scales.

• maj7: Ionian (natural major), Lydian (for #11), sometimes other major modes.
• m7: Dorian (most often), Aeolian, Phrygian (if b2 is wanted).
• 7 (dominant seventh): Mixolydian is the basic choice; for altered dominants — altered, Lydian dominant, whole-tone, diminished half-whole.
• m7b5: Locrian (with natural 2 — half-diminished).
• dim7: diminished whole-half (or half-whole, depending on context and resolution).

[b]How to choose.[/b] Look at the chord tones: the third and seventh define the quality, and alterations (b5, #5, b9, #9, #11) suggest the mode. Consider resolution: a dominant going to minor tends toward altered colors more often than a dominant going to major. Melody, rhythm and style matter more than a list of “correct” scales.

[b]In the app.[/b] The Scales & Modes tab shows diatonic modes in which all chord tones are present ([[modes_overview|compatibility assessment]]); this is a starting point, not a ban on other scales. For non-diatonic chords (for example, augmented) there may be no full matches — that is normal."""
			}
		]
	}
