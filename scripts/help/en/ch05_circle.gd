extends RefCounted

const HelpReference = preload("res://scripts/help/help_reference.gd")

static func chapter() -> Dictionary:
	return {
		"id": "circle",
		"title": "5. Circle of Fifths",
		"articles": [
			{
				"id": "circle_of_fifths",
				"title": "Circle of fifths",
				"body": """The [b]circle of fifths[/b] is a diagram in which keys are arranged by perfect fifths upward (or perfect fourths downward). Moving from C upward by a perfect fifth (7 semitones) gives G, D, A, E, B, F#, C#; each step adds one sharp. Moving from C downward by a perfect fifth (or upward by a perfect fourth) gives F, Bb, Eb, Ab, Db, Gb, Cb; each step adds one flat.

[b]Order of accidentals.[/b] Sharps are added in the order F–C–G–D–A–E–B. Flats are added in the reverse order B–E–A–D–G–C–F. For example, G major has one sharp, F#; D major has two, F# and C#; F major has one flat, Bb; Bb major has two, Bb and Eb.

[b]Relative keys.[/b] Every major key has a relative minor with the same signature: the minor tonic is a minor third (3 semitones) below the major tonic. C / Am, G / Em, F / Dm, and so on. In the table below, # means sharps and b means flats.

""" + HelpReference.circle_table_text("en") + """

[b]How to read it.[/b] 0 is C major / A minor. To the right by sharps: G / Em (1#), D / Bm (2#), A / F#m (3#), E / C#m (4#), B / G#m (5#), F# / D#m (6#), C# / A#m (7#). To the left by flats: F / Dm (1b), Bb / Gm (2b), Eb / Cm (3b), Ab / Fm (4b), Db / Bbm (5b), Gb / Ebm (6b), Cb / Abm (7b).

[b]Enharmonic keys.[/b] In practice F# major (6#) and Gb major (6b) sound identical in pitch but are written differently; C# major (7#) is enharmonic to Db major (5b). The choice of spelling depends on convenience and context ([[accidentals_enharmonic|enharmonic spelling]])."""
			},
			{
				"id": "keys_related",
				"title": "Key relationships and modulation",
				"body": """[b]Related keys[/b] are close in key signature and share chords. First-degree relatives of C major usually include the relative Am, the dominant G major, the subdominant F major, and their relative minors Em and Dm, as well as keys differing by one accidental (for C major these are G, F and their relatives). The closer keys are on the [[circle_of_fifths|circle of fifths]], the more notes and chords they share.

[b]Modulation[/b] is a move to a new key with the new center established. Methods include a common (pivot) chord, the dominant of the new key ([[secondary_dominants|secondary dominant]]), a shared note or a chord from the relative key, and abrupt modulation (a new chord right away). [b]Tonicization[/b] is temporary emphasis on another degree without fully establishing a new center; the boundary between tonicization and modulation depends on duration and context.

[b]Practice.[/b] The circle helps you choose chords: neighboring keys give smooth transitions, distant ones give contrast. For example, C → F → G → C is a classic turn in C major; C → Am → F → G moves through related chords. Jazz often uses downward-fifth motion (ii–V–I, [[substitutions|circle-of-fifths chains]]). There is no ban on moving to distant keys: what matters is that the listener understands the new center."""
			}
		]
	}
