extends RefCounted

const HelpReference = preload("res://scripts/help/help_reference.gd")

static func chapter() -> Dictionary:
	return {
		"id": "intervals",
		"title": "2. Intervals",
		"articles": [
			{
				"id": "interval_basics",
				"title": "What an interval is: degrees and semitones",
				"body": """An [b]interval[/b] is the distance in pitch between two sounds. It is named by the number of degrees (letter steps) and refined by quality: for example, “minor third” or “perfect fifth”. Two notes taken at the same time form a harmonic interval; taken one after another, they form a melodic interval. An interval can go up or down, but it is usually named from the lower note.

[b]Two quantities.[/b] The [b]degree size[/b] is counted by note names: C–E is a third (C, D, E are three degrees), C–G is a fifth. The [b]tone size[/b] is the number of semitones: C–E is 4 semitones, C–G is 7. The same number of degrees can give different qualities: C–E is a major third, C–Eb is a minor third. So an exact name needs both quantities.

[b]Simple and compound.[/b] Simple intervals fit within an octave: from a unison (0 semitones) to an octave (12). Intervals wider than an octave are called [[interval_compound|compound]]: ninth, tenth, eleventh, and so on.

[b]Why it matters.[/b] Intervals make up [[chord_basics|chords]]: a major triad is a major third plus a minor third, the fifth is the basis of stability, and the seventh gives seventh chords their characteristic sound. Understanding intervals makes it easier to build chords, hear melody and understand [[modes_overview|modes]]."""
			},
			{
				"id": "interval_table",
				"title": "Table of simple intervals",
				"body": "Below are the simple intervals from any note upward. In the abbreviations m is minor, M is major, P is perfect, d is diminished and A is augmented.\n\n" + HelpReference.interval_table_text("en") + """

[b]How to read it.[/b] A unison (P1) is the same note. A second is a step to the next degree, a third skips one degree, a fourth skips two, a fifth skips three, a sixth skips four, a seventh skips five, and an octave skips six degrees. Compare from C upward: m3 = Eb (3 semitones), M3 = E (4), P4 = F (5), A4 = F# (6), d5 = Gb (6), P5 = G (7), m7 = Bb (10), M7 = B (11).

[b]Notice.[/b] A4 and d5 sound identical (6 semitones, a [[interval_tritone|tritone]]) but are written and named differently. More on each family: [[interval_second|seconds]], [[interval_third|thirds]], [[interval_fourth|fourths]], [[interval_fifth|fifths]], [[interval_seventh|sevenths]]."""
			},
			{
				"id": "interval_second",
				"title": "Seconds: minor and major",
				"body": """A second is an interval of two degrees, between neighboring notes. A [b]minor second (m2)[/b] is 1 semitone: C–Db, E–F, B–C. A [b]major second (M2)[/b] is 2 semitones, that is, a whole tone: C–D, D–E, F–G.

The second is the “tightest” melodic step. A minor second sounds sharp, often like a leading tone wanting to resolve to a neighboring note; a major second is the natural step of a scale. In chords, a major second appears in [[sus_chords|sus2]] (C–D–G), while minor and major seconds occur in seventh chords between adjacent degrees (for example, in C7, Bb to C is a major second).

[b]Inversion.[/b] A second inverts to a seventh: C–D (M2) → D–C (m7). This is useful to remember when reading chords and intervals from different notes."""
			},
			{
				"id": "interval_third",
				"title": "Thirds: minor and major",
				"body": """A third is an interval of three degrees. A [b]minor third (m3)[/b] is 3 semitones: C–Eb, A–C, E–G. A [b]major third (M3)[/b] is 4 semitones: C–E, F–A, G–B.

The third is the main “character” of a triad: the lower third from the root determines whether a chord is major or minor. In a [[triads|major triad]] there is first a major third, then a minor third (C–E–G); in a minor triad it is first a minor third, then a major third (C–Eb–G). A diminished triad consists of two minor thirds (C–Eb–Gb), and an augmented triad of two major thirds (C–E–G#).

In [[sevenths|seventh chords]], thirds form a chain: for example, Cmaj7 = M3 + m3 + M3. In a melody a third is a recognizable leap; a major third often sounds bright, while a minor third sounds softer and darker (these are common associations). A third inverts to a sixth: C–E (M3) → E–C (m6)."""
			},
			{
				"id": "interval_fourth",
				"title": "Fourths: perfect and augmented",
				"body": """A fourth is an interval of four degrees. A [b]perfect fourth (P4)[/b] is 5 semitones: C–F, D–G, G–C. An [b]augmented fourth (A4)[/b] is 6 semitones: C–F#, F–B. A4 is one of the two [[interval_tritone|tritones]] and sounds tense.

The perfect fourth is a natural step between IV and I in major and minor, the basis of the subdominant function ([[harmonic_functions|S]]). In a [[sus_chords|sus4]] chord the fourth replaces the third: C–F–G. In chains of fourths and fifths ([[substitutions|circle-of-fifths motion]]), intervals of fifths and fourths connect chords.

[b]Inversion.[/b] A perfect fourth inverts to a perfect fifth: C–F → F–C (P5). An augmented fourth inverts to a diminished fifth: C–F# → F#–C (d5)."""
			},
			{
				"id": "interval_fifth",
				"title": "Fifths: diminished, perfect and augmented",
				"body": """A fifth is an interval of five degrees. A [b]perfect fifth (P5)[/b] is 7 semitones: C–G, D–A, E–B. It is one of the most stable intervals and forms the “frame” of a triad. A [b]diminished fifth (d5)[/b] is 6 semitones (C–Gb), a [[interval_tritone|tritone]] that sounds tense. An [b]augmented fifth (A5)[/b] is 8 semitones (C–G#) and is characteristic of the augmented triad ([[triads|Caug]]).

In [[triads|triads]] the fifth connects the root to the fifth degree: major and minor have a perfect fifth, a diminished triad has d5, and an augmented triad has A5. The “power chord” in rock music is a root and a perfect fifth (with no third), so it is neither major nor minor.

[b]Inversion.[/b] A perfect fifth inverts to a perfect fourth: C–G → G–C (P4). A diminished fifth inverts to an augmented fourth, and an augmented fifth to a diminished fourth."""
			},
			{
				"id": "interval_seventh",
				"title": "Sevenths: diminished, minor and major",
				"body": """A seventh is an interval of seven degrees. A [b]minor seventh (m7)[/b] is 10 semitones: C–Bb, G–F. A [b]major seventh (M7)[/b] is 11 semitones: C–B, F–E. A [b]diminished seventh (d7)[/b] is 9 semitones: C–Bbb (sounds like A), characteristic of the diminished seventh chord.

The seventh is the “signature” interval of [[sevenths|seventh chords]]. In a dominant seventh chord (C7 = C–E–G–Bb) the minor seventh together with the major third forms a tritone (E–Bb) that wants to resolve to the tonic. A major seventh (Cmaj7 = C–E–G–B) sounds softer and more colorful. The diminished seventh in dim7 is symmetrical: C–Eb–Gb–Bbb (C–Eb–Gb–A) consists of minor thirds.

[b]Inversion.[/b] A minor seventh inverts to a major second: C–Bb → Bb–C (M2). A major seventh inverts to a minor second: C–B → B–C (m2)."""
			},
			{
				"id": "interval_quality",
				"title": "Interval quality: minor, major, perfect, diminished, augmented",
				"body": """Quality refines an interval within its degree size. For unisons, fourths, fifths and octaves the word [b]perfect[/b] is used (P1, P4, P5, P8). For seconds, thirds, sixths and sevenths it is [b]minor[/b] or [b]major[/b] (m2/M2, m3/M3, m6/M6, m7/M7). If an interval is a semitone narrower than a minor or perfect one, it is [b]diminished[/b] (d); if it is a semitone wider than a major or perfect one, it is [b]augmented[/b] (A).

Examples from C: m2 = Db (1), M2 = D (2), m3 = Eb (3), M3 = E (4), P4 = F (5), A4 = F# (6), d5 = Gb (6), P5 = G (7), A5 = G# (8), m6 = Ab (8), M6 = A (9), d7 = Bbb/A (9), m7 = Bb (10), M7 = B (11), P8 = C (12).

[b]Enharmonic traps.[/b] The same sound can be a different interval: A4 (C–F#) and d5 (C–Gb) are both 6 semitones but differ in spelling; d7 (C–Bbb) sounds like M6 (C–A). Quality is determined by spelling and meaning within the chord, not only by the number of semitones. In the app, with simple note names, the interval is shown according to the chord structure."""
			},
			{
				"id": "interval_tritone",
				"title": "Tritone: augmented fourth and diminished fifth",
				"body": """A [b]tritone[/b] is an interval of 6 semitones (three whole tones). Depending on spelling it is an [b]augmented fourth (A4)[/b], for example C–F#, or a [b]diminished fifth (d5)[/b], for example C–Gb. They sound identical, but play different roles in chords.

The tritone is one of the main sources of tension. A4 usually resolves outward (F#→G), and d5 inward (Gb→F), depending on context. In a dominant seventh chord (C7) the tritone is formed by the third E and the seventh Bb: E pulls upward to F, and Bb downward to A (or to F). In a diminished seventh chord (Cdim7 = C–Eb–Gb–Bbb) tritones arise between several pairs of notes.

[b]Not dogma.[/b] In classical harmony the tritone often requires resolution, but in jazz, rock and contemporary music it can be a color in its own right (for example, in chords with b5 or in tritone substitution — [[substitutions|replacing V7 with bII7]]). Perception depends on style and surroundings."""
			},
			{
				"id": "interval_inversion",
				"title": "Inversion of intervals",
				"body": """An [b]interval inversion[/b] moves the lower note up an octave (or the upper note down). The degree numbers of the original and inverted intervals add up to 9: unison ↔ octave, second ↔ seventh, third ↔ sixth, fourth ↔ fifth. Quality flips to the opposite: minor ↔ major, perfect stays perfect, augmented ↔ diminished.

Examples: C–E (M3, 4 semitones) → E–C (m6, 8 semitones); C–Eb (m3) → Eb–C (M6); C–G (P5) → G–C (P4); C–F (P4) → F–C (P5); C–D (M2) → D–C (m7); C–B (M7) → B–C (m2); C–F# (A4) → F#–C (d5); C–Gb (d5) → Gb–C (A4).

[b]Where it helps.[/b] Interval inversion helps calculate intervals quickly from any note, understand [[inversions|chord inversions]] and read letter chord symbols: for example, a first-inversion triad has the third in the bass, where the original chord's third ended up at the bottom. In melody it helps hear leaps as complementary intervals (a sixth is an inverted third)."""
			},
			{
				"id": "interval_consonance",
				"title": "Consonance and dissonance",
				"body": """[b]Consonance[/b] is a euphonious, stable combination; [b]dissonance[/b] is a tense one that calls for continuation. Classical theory distinguishes perfect consonances (unison, perfect fifth, octave), imperfect consonances (minor and major thirds, minor and major sixths) and dissonances (seconds, sevenths, tritones). The perfect fourth has a special historical place: in two-part writing it can sound like a dissonance, while in chords it acts as a stable element.

[b]Context matters more than a list.[/b] In jazz and pop, sevenths, seconds and tritones often sound like color rather than a “mistake”. Dissonance is not always bad: it creates motion, tension and resolution. In a Cmaj7 chord the major seventh B–C sounds gently tense, while in C7 the tritone E–Bb is sharper.

[b]How to use it.[/b] In [[phrase_melody|melody]] and [[voicings_register|voice leading]] dissonances are usually balanced with consonances: sharp intervals on strong beats resolve by smooth motion. The perception of consonance depends on timbre, register, style and culture, so this is a guide, not an absolute law."""
			},
			{
				"id": "interval_compound",
				"title": "Compound intervals",
				"body": """Intervals wider than an octave are called [b]compound[/b]. They are obtained by adding an octave to a simple interval: ninth (octave + second), tenth (octave + third), eleventh (octave + fourth), twelfth (octave + fifth), thirteenth (octave + sixth). For example, from C upward: D5 is a ninth (14 semitones), E5 a tenth (16), F5 an eleventh (17), G5 a twelfth (19), A5 a thirteenth (21).

In notation and solfège, compound intervals are often reduced to simple ones by subtracting an octave: a ninth = second + octave, a tenth = third + octave. In chord symbols, 9, 11 and 13 mean exactly such extensions: C9 includes D (the ninth degree), C11 includes F, C13 includes A. In jazz and popular music, 9/11/13 extensions are common but require careful voicing: lower extensions can clash with the third.

The app uses only simple intervals and basic seventh chords, but understanding compound intervals will help you read chords and grow further."""
			},
			{
				"id": "interval_ear",
				"title": "How to hear intervals",
				"body": """Ear training develops through comparison: listen to an interval and name not only the notes but also its quality. Start with contrasts: octave (12 semitones), perfect fifth (7), major third (4), minor third (3), perfect fourth (5). Then add seconds, sixths, sevenths and the tritone.

Useful techniques: sing the interval from a comfortable note (for example, C4) and check it on an instrument; play the interval upward and downward; compare a minor and a major third side by side (C–Eb and C–E); sing a scale by degrees and highlight the desired degree. In the app, the Note & Chord tab lets you listen to notes and chords, then check the structure with the interval labels in the tonic filter.

[b]Associations.[/b] Familiar melody fragments are often used as mnemonics (an ascending perfect fifth, major third, minor third, and so on). These are common associations, not universal meanings: the same third can sound different depending on mode, register and chord. Over time, rely on comparing intervals with one another rather than only on “song hints”."""
			}
		]
	}
