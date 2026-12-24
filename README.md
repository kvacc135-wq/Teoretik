# Teoretik

**Teoretik** — бесплатное учебное приложение по теории музыки для Windows. Оно помогает разобраться, как связаны аккорды, лады, ступени, мелодия и фраза: от выбора тоники и аккорда до прослушивания последовательности и просмотра табулатуры для гитары.

Приложение создавалось как удобная шпаргалка для себя с возможностью сразу поэкспериментировать с аккордами. В дальнейшем решил развить проект в приложение, которое было бы удобно любому желающему.

Приложение написано на **Godot 4.7** и распространяется как портативный `.exe` для Windows x64 — установка не требуется.

Актуальная сборка в разделе Releases.

---

## Что умеет приложение

- **Нота и аккорд** — выбор тоники и типа аккорда (мажор, минор, уменьшённый, увеличенный, sus2/sus4, септаккорды), обращения, показ только нот аккорда, прослушивание ноты и аккорда.
- **Гаммы и лады** — семь диатонических ладов, проверка совместимости с выбранным аккордом, отличия от ионийского лада, другие тоники.
- **Ступени** — трезвучия и септаккорды на ступенях лада, их роли и пояснения, варианты завершения (каденции).
- **Редактор фразы** — последовательность шагов с аккордом и нотой мелодии, неограниченное число шагов, повтор по умолчанию, автоматическая раскладка аккордов в одной октаве, подсказки «устойчиво / напряжение / вне лада».
- **Табулатура** — стандартный строй E–A–D–G–B–E, лады 0–12, отдельные блоки аккордов и мелодии, прослушивание гитарными сэмплами, повтор по умолчанию.
- **Справка** — 10 глав и 66 статей по теории музыки на русском и английском языках; термины-ссылки открывают нужные статьи.
- **Настройки** — язык интерфейса, масштаб шрифта 80–160%, бемольные обозначения нот.

Звук:

- **Басс-секвенсор** — 435 Гц.
- **Гитара** — 440 Гц, записанные сэмплы для ладов 0–12.
- Октавы по умолчанию: для баса — 4 для аккордов и мелодии, для гитары — 3 для аккордов и мелодии.

---

## Как запустить

1. Скачайте `Teoretik_0.7.exe` из раздела **Releases** на GitHub.
2. Запустите файл — установка не нужна.
3. При первом запуске интерфейс открывается на английском языке.
4. Чтобы включить русский, откройте вкладку **Settings** и выберите **Русский** в поле **Interface language**. Выбор сохраняется между запусками.

Требования: Windows 10/11 x64. Для исходников — Godot 4.7 или новее.

---

## Краткая инструкция

### 1. Нота и аккорд

1. Выберите тонику на сетке из 12 нот.
2. Выберите тип аккорда в списке.
3. При необходимости выберите обращение в разделе формы аккорда.
4. Нажмите **Play note** или **Play chord**, чтобы услышать результат.
5. Кнопка **Show chord tones only** оставляет на сетке только ноты выбранного аккорда и показывает интервалы от корня.

### 2. Гаммы и лады

1. В списке слева показаны лады от выбранной тоники: сначала подходящие аккорду, затем неполные совпадения.
2. Нажмите на лад, чтобы увидеть его ноты, формулу ступеней, отличия от ионийского и пояснение.
3. Выбранный лад используется на вкладках **Ступени** и **Редактор фразы**.
4. Внизу показаны другие тоники, от которых тот же аккорд входит в лад полностью.

### 3. Ступени

1. Здесь видны трезвучие и септаккорд на каждой ступени активного лада.
2. Под каждой ступенью указана её роль и причина.
3. В разделе **Варианты завершения** предложены три типовых оборота к тонике с пояснениями.

### 4. Редактор фразы

1. Нажмите **+ Добавить шаг**, чтобы добавить шаг; кнопка `×` удаляет шаг.
2. В каждом шаге выберите **аккорд** (ступень лада или «нет аккорда») и **ноту мелодии** (или паузу).
3. **Повторять** включено по умолчанию: фраза звучит по кругу.
4. **Аккорды в одной октаве** включено по умолчанию: обращения подбираются так, чтобы аккорды не прыгали вверх.
5. Нажмите **▶ Прослушать**, чтобы услышать последовательность; **■ Стоп** останавливает воспроизведение.
6. Под шагами показана приблизительная сводка: устойчивые шаги, напряжение, ноты вне лада.

### 5. Табулатура

1. Фраза из редактора автоматически показывается в стандартном строе.
2. Верхний блок — аккорды по шагам, нижний — мелодия.
3. Цифра — лад, `0` — открытая струна, `×` — струна не играет, `—` — пауза или нет аккорда.
4. Нажмите **▶ Прослушать** — табулатура прозвучит гитарными сэмплами. **Повторять** включено по умолчанию.
5. Поддерживаются лады 0–12 (до E5). Если нота выше, приложение предупредит: выберите октаву мелодии ниже или транспонируйте фразу.
6. Добавлена поддержка разных форм и апликатур аккордов.
7. Реализован простой алгоритм рекурсивного перебора в режиме **авто**, чтобы апликатуры не бегали по грифу и были удобны для игры.

### 6. Справка

1. Откройте вкладку **Справка**.
2. Главы идут по порядку: основы звука, интервалы, аккорды, лады, круг квинт, гармония, ритм, гитара, практика.
3. Ссылки в тексте открывают нужные статьи; кнопка **← Назад** возвращает на вкладку, откуда вы пришли.

### 7. Настройки

- **Язык интерфейса** — русский / английский; интерфейс и справка переключаются сразу.
- **Масштаб шрифта** — от 80% до 160%.
- **Бемольные обозначения** — показывать `Db` вместо `C#`.
- **Задержка** — позволяет настроить проигрывание нот в аккорде, добиваясь удобного на слух звучания.

Выбранный язык, масштаб шрифта и источник звука сохраняются между запусками.

---

## Запуск из исходников

1. Установите Godot 4.7 или новее.
2. Откройте файл `project.godot` в Godot.
3. Нажмите **F5**, чтобы запустить проект.
4. Для сборки `.exe`: **Project → Export → Windows Desktop → Export Project**.

```powershell
godot --headless --path . --script res://tests/test_runner.gd
```

---

## Структура проекта

- `scripts/` — исходный код приложения: интерфейс, теория музыки, звук, справка.
- `scenes/` — основная сцена.
- `tone/` — звуковые сэмплы баса и гитары.
- `tests/` — автоматические проверки логики.

---

## Источники и материалы

Теория музыки в справке сверялась с несколькими источниками: Open Music Theory, «Music Theory for the 21st-Century Classroom» Р. Хатчинсона, musictheory.net, «Элементарной теорией музыки» И. Способина, работами Kostka / Payne «Tonal Harmony», Piston «Harmony», Mark Levine «The Jazz Theory Book» и гитарными справочниками. Полный список приведён в статье справки **Sources and how facts were checked**.

Звуковые сэмплы записаны и сгенерированы автором проекта в DAW.

---

## English (short version)

**Teoretik** is a free music-theory learning app for Windows, built with Godot 4.7. It helps you explore how chords, modes, scale degrees, melody and phrases relate to one another, with audio playback and guitar tablature.

### Features

- **Note & Chord** — choose a tonic and chord type, inversions, filter chord tones, play a note or chord.
- **Scales & Modes** — seven diatonic modes, compatibility with the selected chord, differences from Ionian, other tonics.
- **Degrees** — triads and seventh chords on each degree, their roles, cadence ideas.
- **Phrase Editor** — add any number of steps with a chord and a melody note, loop and “Chords in one octave” enabled by default, stability/tension hints.
- **Tablature** — standard tuning E–A–D–G–B–E, frets 0–12, separate chord and melody blocks, guitar-sample playback, loop enabled by default.
- **Help** — 10 chapters and 66 articles in Russian and English, with clickable term links.
- **Settings** — interface language, font scale 80–160%, flat note names.

### Run

1. Download `Teoretik_0.6.5.exe` from the `release` folder or from GitHub **Releases**.
2. Run it — no installation is required. Windows 10/11 x64 is required.
3. The interface opens in English on first launch. To switch to Russian, open **Settings** and choose **Русский** under **Interface language**. The choice is saved.

Sound source and octaves are in the header:

- Bass sequencer — 435 Hz, default octaves 4 for chords and melody.
- Guitar — 440 Hz, default octaves 3 for chords and melody.

### Quick start

1. On **Note & Chord**, pick a tonic, a chord type and an inversion, then press **Play note** or **Play chord**.
2. Open **Scales & Modes** and select a fitting mode to study its notes and differences.
3. On **Degrees**, view the triads, seventh chords and cadence ideas for the active mode.
4. On **Phrase Editor**, add steps, choose a chord and melody note, and press **▶ Play**. Loop and “Chords in one octave” are on by default.
5. Open **Tablature** to see the phrase for standard guitar tuning and play it with guitar samples. Frets above 12 are not shown; choose a lower melody octave or transpose the phrase.
6. **Help** contains the full theory guide; use the links inside the text to jump between articles.

### Build and test

Open `project.godot` in Godot 4.7+, press **F5** to run, or use **Project → Export → Windows Desktop** to build the executable.

Run the test suite headlessly:

```powershell
godot --headless --path . --script res://tests/test_runner.gd
```

### Credits

The Help section was checked against Open Music Theory, R. Hutchinson’s “Music Theory for the 21st-Century Classroom”, musictheory.net, Sposobin’s “Elementary Music Theory”, Kostka/Payne’s “Tonal Harmony”, Piston’s “Harmony”, Mark Levine’s “The Jazz Theory Book” and guitar references. The full list is in the Help article **Sources and how facts were checked**.

All audio samples were recorded or generated by the project author in a DAW.

The project is a free educational tool.
