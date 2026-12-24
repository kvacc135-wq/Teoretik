extends RefCounted

static func chapter() -> Dictionary:
	return {
		"id": "guitar",
		"title": "8. Guitar and Tablature",
		"articles": [
			{
				"id": "guitar_tab",
				"title": "Standard tuning and tablature",
				"body": """[b]Standard tuning[/b] of a six-string guitar (from string 6 to string 1): E2–A2–D3–G3–B3–E4. String 6 is the lowest (thickest), and string 1 is the highest (thinnest). In tablature the top line usually corresponds to string 1 (high e) and the bottom line to string 6 (low E). The app labels the lines “1 · e” … “6 · E”.

[b]How to read tablature.[/b] A number on a line is the fret number: 0 means an open string, 1 the first fret, 2 the second, and so on. A × means the string does not sound (it is muted or not picked). If numbers are stacked in the same column, the notes are played together — that is a chord; if columns run left to right, they are played in sequence. In the app one column is one phrase step (2.5 seconds), so rhythm is not written: you choose it.

[b]Tuning and range.[/b] The app includes recorded guitar samples for frets 0–12 in standard tuning: from E2 (open string 6) to E5 (string 1, fret 12). Therefore the tablature shows and sounds only frets 0–12; notes above E5 are not displayed — the app warns about this. For other tunings (Drop D, Eb tuning, open tunings) the fingerings would be different; the app uses only standard tuning with no capo.

[b]Sound.[/b] On the Tablature tab, the “Play” button uses the recorded guitar samples to play exactly the strings and frets shown in the columns (the chord and melody of a step together, steps every 2.5 s; there are “Stop” and “Loop”). The “Sound” selector in the header does not affect tablature: it is always guitar there. The bass sequencer in the app is tuned to 435 Hz and the guitar to 440 Hz; this is a small pitch difference, not a bug."""
			},
			{
				"id": "guitar_shapes",
				"title": "Chord shapes, barre and inversions on guitar",
				"body": """A [b]fingering (shape)[/b] is a specific placement of fingers on the fretboard. The same [[chord_basics|chord]] can be played in different ways: an open shape, a barre, three or four strings, an [[inversions|inversion]] with a different bass. For example, C major can be open x32010, a barre at 8-10-10-9-8-8, or the C/G inversion 332010. All shapes use the same chord tones, but they sound different: register, density, ease of changing shapes and timbre all change.

[b]Open and movable shapes.[/b] C — x32010, D — xx0232, E — 022100, G — 320003, A — x02220; minor: Am — x02210, Dm — xx0231, Em — 022000. The movable E major shape moved up to fret f gives a major chord with its root on string 6 (F — 133211, F# — 244322, G — 355433). The A major shape gives a chord rooted on string 5 (Bb — x13331, B — x24442, C — x35553). A barre is a technique where the index finger presses several strings at one fret. Many shapes follow the CAGED system: five basic forms (C, A, G, E, D) that can be moved along the neck to play a chord from any note.

[b]How the app chooses.[/b] On the Tablature tab each chord step has several available fingerings within frets 0–12, and the shape is chosen with neighbouring steps in mind. The “Shapes” selector in the tab header sets the mode:

• [b]Auto[/b] — minimizes movement between steps and favors open strings in low positions.
• [b]Low position[/b] — prefers frets 0–5.
• [b]High position[/b] — prefers frets 6–12.

The mode is a selection hint, not a restriction: if no suitable shape exists in the preferred region, the app takes the nearest one. Click a chord column in the tablature to choose a specific shape manually; the “Auto” item in that menu restores automatic selection for the step. A manual choice stays with the step until its chord or the number of steps changes.

[b]Sound and delay.[/b] Chords sound with the recorded guitar samples exactly on the shown strings and frets; octaves and inversions from other tabs do not affect tablature. In Settings you can set a delay between chord notes: at 0 ms all notes start together, while 25 ms and more produce a live guitar downstroke (from string 6 to string 1); the melody always starts at the beginning of the step.

[b]Tip.[/b] Learn shapes in blocks: first C, A, G, E, D and Am, Em, Dm, then movable E/A shapes and barres. Check the notes against the tablature, listen to the chord and try different fingerings: the same harmony sounds thinner and more tense in a high position, and denser and warmer in a low one."""
			},
			{
				"id": "guitar_melody",
				"title": "Melody on the fretboard and choosing a position",
				"body": """The same note can be played on different strings in different positions: for example, E4 is the open 1st string, fret 5 of the 2nd string, or fret 9 of the 3rd string. For a melody one chooses the position that is convenient for the sound and the hand.

[b]The app's rule.[/b] In the melody tablature the string and fret are chosen automatically: first the lowest fret (0, 1, 2…), and on a tie, the thinner string. For example, C4 is played on string 2 (B) at fret 1, not on string 3 at fret 5; E4 is the open 1st string; E5 is string 1, fret 12. This keeps the melody in a convenient position and avoids large leaps.

[b]Limitations.[/b] In the first version the app shows notes up to E5 (string 1, fret 12). If a note is higher (for example, in melody octave 5 with a high tonic), the step is marked with a warning. You can choose a lower melody octave in the header or transpose the phrase. The melody is displayed in a separate block below the chords: this is not a combined “chord + melody” tablature, but two independent blocks — you can strum or pick the chords and play the melody separately.

[b]How to play.[/b] Read left to right: the step number and note are labeled above the column, and the number on the line is the fret. If the melody is separate, play the accompaniment from the chord block and the melody from the lower block, matching the step numbers."""
			},
			{
				"id": "capo_transpose",
				"title": "Capo and transposition",
				"body": """A [b]capo[/b] is a clamp that raises the guitar's tuning by the chosen fret. If you put a capo on fret 2 and play a C shape (x32010), D major actually sounds: all notes are raised by 2 semitones. The shape stays convenient while the key changes.

[b]How to calculate.[/b] Sounding key = shape key + capo fret (in semitones). For example, G shape + capo 2 = A; Em shape + capo 3 = Gm; C shape + capo 5 = F. Conversely, to play in D with a capo on fret 2, use a C shape. When transposing, remember that the app's fingerings are for standard tuning without a capo — when playing with a capo, the actual notes will be higher.

[b]Other tunings.[/b] In Drop D the 6th string is lowered to D (D–A–D–G–B–E); in Eb tuning all strings are lowered by a semitone; in open tunings (Open G, DADGAD) chords sound different. These tunings are not supported by the app; this article is here so you understand why the same shape gives different notes in another tuning.

[b]Tip for beginners.[/b] First master standard tuning without a capo and learn to check notes against tablature. A capo is a convenient tool for changing key to suit a voice, but it is better to understand theory in standard tuning."""
			}
		]
	}
