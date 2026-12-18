# Задание: вторичные доминанты под Pro (ядро + экран «Аккорды»)

Ветка: `feature/secondary-dominants` (от `feature/harness-models`)

Модель / reasoning: тестировщик Sonnet, medium; писатель Sonnet, medium — обычная фича по чёткому API, сложное место одно (написание нот), оно закрыто тестами.

## Цель
Первый Pro-шаг «за пределы тональности»: на экране «Аккорды» под семью аккордами — вторичные доминанты (в до мажоре A7 → Dm, B7 → Em, C7 → F, D7 → G, E7 → Am). С Pro их можно выбрать, услышать и увидеть на клавиатуре/грифе; без Pro они видны приглушёнными с замком, нажатие показывает экран «Pro». Секвенсор — следующей задачей, здесь не трогаем.

## Критерии приёмки

### Ядро (`ChordLabCore`)
1. Новый тип в новом файле `ChordLabCore/Sources/ChordLabCore/SecondaryDominant.swift`:
   ```swift
   /// A dominant seventh chord a fifth above a chord of the key, leading to it from outside the key.
   public struct SecondaryDominant: Hashable, Identifiable, Sendable {
       public var id: Int { target.degree }
       /// The triad of the key it resolves to.
       public let target: DiatonicChord
       /// Root, major third, perfect fifth, minor seventh.
       public let notes: [PitchClass]
       /// The notes spelled from the root letter a fifth above the target's letter: A C# E G, not A Db E G.
       public let noteNames: [String]
       public var root: PitchClass { get }
       /// `E7`.
       public var name: String { get }
       /// `V7/vi`: `V7/` and the target's `romanNumeral`.
       public var romanNumeral: String { get }
       /// Close position from the root near middle C, the same rule as `DiatonicChord.midiNotes`.
       public var midiNotes: [Int] { get }
       /// Same search and order as `DiatonicChord.guitarFingerings`.
       public var guitarFingerings: [GuitarFingering] { get }
   }
   extension Key {
       /// In target-degree order. Skips diminished targets and dominants whose four notes all lie in the scale.
       public var secondaryDominants: [SecondaryDominant] { get }
   }
   ```
2. До мажор: A7 (V7/ii, A C# E G), B7 (V7/iii, B D# F# A), C7 (V7/IV, C E G Bb), D7 (V7/V, D F# A C), E7 (V7/vi, E G# B D). G7 → C нет: все ноты в гамме. Bdim не цель.
3. Ля минор: E7 → Am (V7/i, E G# B D), A7 → Dm (V7/iv), B7 → Em (V7/v, B D# F# A), C7 → F (V7/VI, C E G Bb), D7 → G (V7/VII). G7 → C нет: все ноты в гамме. Bdim не цель.
4. Написание с бемолями и диезами по букве: в фа мажоре V7/ii — D7 (D F# A C), V7/IV — F7 (F A C Eb); в ми-бемоль мажоре V7/vi — G7 (G B D F), V7/ii — C7 (C E G Bb); в фа-диез мажоре V7/ii — D#7 (D# F## A# C#) — двойной диез пишется `##`.
5. `midiNotes` и `guitarFingerings` для E7 в до мажоре: midi `[64, 68, 71, 74]`, первая аппликатура звучит только нотами E G# B D и в ней есть корень E.
6. Общий код аппликатур не дублировать: алгоритм из `DiatonicChord.guitarFingerings` вынести во внутреннюю функцию по нотам и корню, обоим типам её вызывать. Существующие тесты аппликатур не меняются и проходят.

### Экран «Аккорды» (`ChordLab`)
7. Флаг Pro: `@AppStorage("isPro") var isPro = false`. В настройках, только в `#if DEBUG`, переключатель «Pro (debug)». Покупки пока нет.
8. Под семью карточками заголовок «Beyond the key» («Вне тональности») с меткой «Pro» и карточки вторичных доминант текущей тональности. Карточка: `romanNumeral`, `name`, ноты, строка «→ Am». Стиль как у `ChordCard`, без вариантов и без роли. Ширина/столбцы как у основной сетки (`CardGrid`).
9. Доступность карточки: одна кнопка, label `"V7/vi, E7, leads to Am"` (начинается с numeral и запятой — `card("V7/vi")` её находит). Выбранная — трейт `.isSelected`.
10. Pro включён: нажатие выбирает карточку — клавиатура показывает её ноты (accessibilityValue клавиатуры `E G# B D`), гриф — её аппликатуры, звучит как обычный аккорд (`playsChordOnTap`). Выбор вторичной доминанты снимает выбор с диатонической карточки и наоборот. Повторное нажатие снимает выбор. Смена тональности снимает выбор вторичной доминанты.
11. Pro выключен: карточки приглушены (opacity ~0.5) с иконкой `lock.fill`; accessibilityValue `"Pro"`. Нажатие ничего не выбирает и не играет, а открывает лист: заголовок навигации «Pro», текст «Chords from outside the key are part of Pro. Purchases are coming soon.» и кнопка «Done», которая закрывает лист.
12. В легенде («How to read») секция «Beyond the key»: «A dominant seventh a fifth above a chord pulls into it from outside the key: E7 → Am.»
13. Все новые строки — в `Localizable.xcstrings` с переводом ru. Править его Python-ом: `json.dump(indent=2, ensure_ascii=False)`, перевод строки в конце файла сохранить.

## UI-тесты (тестировщик, класс `SecondaryDominantUITests`)
- По умолчанию (Pro выключен): на «Chords» есть `card("V7/vi")` с value `Pro`; нажатие открывает навбар «Pro»; «Done» его закрывает; карточка не выбрана; значение клавиатуры по-прежнему «No chord selected».
- Запуск с `-isPro YES` (к обычным аргументам `english + silent + reset`): нажатие `card("V7/vi")` → выбрана, клавиатура `E G# B D`; нажатие `card("I")` → I выбрана, V7/vi нет; повторное нажатие на выбранную вторичную доминанту снимает выбор.
- Карточки V7/I в до мажоре нет.
Тестировщик сам находит, как адресовать клавиатуру (см. `KeyboardView` и существующие тесты).

## Файлы
- Можно менять: `ChordLabCore/Sources/ChordLabCore/SecondaryDominant.swift` (новый), `ChordLabCore/Sources/ChordLabCore/Guitar.swift`, `ChordLab/KeyView.swift`, `ChordLab/KeyboardView.swift`, `ChordLab/FretboardView.swift` (если нужно принять ноты вместо `DiatonicChord`), новый `ChordLab/SecondaryDominantCard.swift`, `ChordLab/SettingsView.swift`, `ChordLab/LegendView.swift`, `ChordLab/Localizable.xcstrings`. Новые файлы в `ChordLab/` подхватываются группой проекта сами (synchronized folder) — проверь сборкой.
- Тестировщик: `ChordLabCore/Tests/ChordLabCoreTests/SecondaryDominantTests.swift`, `ChordLabUITests/SecondaryDominantUITests.swift`.
- Нельзя: тесты (писателю), `SequencerView.swift`, `Progression.swift`, всё остальное.

## Контекст
- `Key.diatonicChords`, `Key.noteNames` (подбор букв), `DiatonicChord.midiNotes`, `DiatonicChord.romanNumeral` — `ChordLabCore/Sources/ChordLabCore/Key.swift`.
- Аппликатуры: `ChordLabCore/Sources/ChordLabCore/Guitar.swift`.
- Экран: `ChordLab/KeyView.swift` (выбор через `selectedDegree`/`selectedVariant`, `select(_:)`), карточка `ChordLab/ChordCard.swift`, сетка `CardGrid`.
- UI-тесты: базовый класс `ChordLabUITests/ChordLabUITestCase.swift` (`launch(arguments:)`, `card(_:)`).

## Вне задачи
Секвенсор и сохранение прогрессий с вторичными доминантами, StoreKit, заимствованные и увеличенные аккорды, переходы/настроение к вторичным доминантам на карточках.
