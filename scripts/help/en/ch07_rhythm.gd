extends RefCounted

static func chapter() -> Dictionary:
	return {
		"id": "rhythm",
		"title": "7. Rhythm, Meter and Tempo",
		"articles": [
			{
				"id": "rhythm_basics",
				"title": "Pulse, beat, bar and time signature",
				"body": """[b]Rhythm[/b] is the organization of sounds and silences in time. The [b]pulse[/b] is the steady beat we feel in music; a [b]beat[/b] is a unit of the pulse. [b]Meter[/b] is the system of strong and weak beats; a [b]bar[/b] is the span of music from one strong beat to the next.

A [b]time signature[/b] is written as a fraction: the top number shows how many beats are in a bar, and the bottom number shows the duration of a beat. 4/4 is four quarter-note beats, with strong beats on 1 and 3 (1 being the main one); 3/4 is three quarters (a waltz); 2/4 is two quarters (a march). 6/8 is a compound meter: six eighth notes grouped in threes, that is, two main dotted-quarter beats. 3/8 and 6/8 sound different even though both involve eighth notes.

[b]Strong and weak beats.[/b] Chord tones and structural notes naturally fall on strong beats, while passing tones, neighbor tones and syncopations fall on weak beats. In 4/4 we distinguish the strong first beat, the relatively strong third beat, and the weak second and fourth beats.

[b]In the app.[/b] The Phrase Editor does not use bars and time signatures explicitly: each step sounds for 2.5 seconds, then the next begins. This is a simplification for listening to harmony, not a full rhythmic sequencer. For real guitar playing or a DAW, add rhythm yourself."""
			},
			{
				"id": "note_values",
				"title": "Note values, rests, dots and triplets",
				"body": """The basic note values are: [b]whole[/b] (4 quarters), [b]half[/b] (2), [b]quarter[/b] (1), [b]eighth[/b] (1/2), [b]sixteenth[/b] (1/4), [b]thirty-second[/b] (1/8). Each next value is half as long as the previous one. A [b]rest[/b] is a span of silence of the same duration.

A [b]dot[/b] to the right of a note increases its duration by one and a half times: a dotted quarter = 1.5 quarters; a dotted quarter + eighth is a characteristic rhythm. A [b]tie[/b] joins two notes of the same pitch into one duration (or shows that the note is held without re-attacking). A [b]triplet[/b] divides a duration into three equal parts instead of two: three eighth notes in the space of a quarter sound like an even triple pulse.

[b]How to count.[/b] In 4/4 quarters are counted “one, two, three, four”; eighths “one-and, two-and, three-and, four-and”; sixteenths “one-e-and-a…”. In 6/8 the main beats are two dotted quarters, each divided into three eighths (“one-and-a, two-and-a”). Accurate durations matter more than speed: better slow and even than fast and smeared."""
			},
			{
				"id": "syncopation_groove",
				"title": "Syncopation, swing and groove",
				"body": """[b]Syncopation[/b] is an accent or sound on a weak beat (or between beats) that disrupts the expected alternation of strong and weak beats. An example in 4/4: an accent on the “and” before a strong beat, or on the second/fourth beat. Syncopations create a sense of drive and lightness.

[b]Swing[/b] is performing a pair of eighth notes unevenly: the first longer, the second shorter (roughly 2:1, though the exact proportion depends on style and tempo). Notation often writes even eighths, while the performer supplies the feel. In swing, not only durations but also accents on weak beats matter.

[b]Groove[/b] is the feeling of rhythmic “rocking” that arises from the interaction of drums, bass and accompaniment. It depends on micro-timing shifts, accents and timbre. In popular music, groove is often more important than complex harmony: the same chord can feel different in different rhythmic patterns.

[b]Practice.[/b] Play one note or chord with a metronome and move the accent to different beats; sing a rhythm while tapping the pulse; then transfer the pattern to your instrument. The app does not set rhythm — steps are fixed — so use a metronome separately for rhythm practice."""
			},
			{
				"id": "tempo_bpm",
				"title": "Tempo, BPM and agogic",
				"body": """[b]Tempo[/b] is the speed of performance. It is measured in [b]BPM[/b] (beats per minute): 60 BPM = one quarter per second, 90 BPM = one and a half beats per second, 120 BPM = two. A metronome gives steady clicks; in modern DAWs tempo sets the grid and note durations.

[b]Markings.[/b] Academic music often indicates tempo with words: Largo (slow), Andante (at a walking pace), Moderato (moderate), Allegro (fast), Presto (very fast). These terms are not exact: Allegro can differ depending on era and character.

[b]Agogic and rubato.[/b] Small accelerations and slowdowns within a phrase are called agogic; rubato is “stealing” time, when a performer slightly deviates from the meter for expressiveness. Dance and pop music usually keep tempo steady and create expression through accents and syncopation.

[b]In the app.[/b] Tempo is not adjustable: steps follow a fixed 2.5-second interval so you can listen to harmony and melody without setting up a DAW. When playing guitar or recording in Reaper, you choose tempo and durations yourself."""
			},
			{
				"id": "harmonic_rhythm",
				"title": "Harmonic rhythm",
				"body": """[b]Harmonic rhythm[/b] is the rate at which chords change. A chord can last a bar, half a bar, two beats or several bars. Frequent chord changes create motion and density; rare changes give a sense of space and stability.

In 4/4 typical patterns are: one chord per bar (C | F | G | C), two chords per bar (C–Am | F–G), a change on every beat (C–Am–F–G). In jazz, chords often change every two or four beats; in blues, per bar. Harmonic rhythm interacts with melody: at a chord change it is natural to change to a chord tone, while within the bar motion can be filled with non-chord tones.

In the app one step = one chord (and one melody note) lasting 2.5 seconds. To make a chord sound longer, repeat it in following steps (the chord restarts at the step boundary) or use empty steps for rests. For more flexible harmonic rhythm, a DAW or live playing is better suited."""
			}
		]
	}
