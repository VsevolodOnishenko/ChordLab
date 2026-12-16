# Задание: ядро секвенсора — прогрессия и подсказки «куда дальше»

Ветка: `feature/sequencer-core`

## Цель
Пользователь набирает последовательность до 16 аккордов тональности, включая варианты. После каждого аккорда приложение подсказывает, куда двинуться дальше: насколько естественен переход и какое настроение он даёт. Этот шаг — только логика в `ChordLabCore`, экран будет следующей задачей.

## API
```swift
/// Как следующий аккорд меняет настроение.
public enum ChordMood: Sendable {
    case brighter    // светлее
    case darker      // грустнее
    case tension     // напряжение, тянет домой
    case resolution  // разрешение, возвращение домой
}

public struct ChordSuggestion: Hashable, Sendable {
    public let chord: DiatonicChord           // всегда трезвучие
    public let strength: TransitionStrength?  // nil, если прогрессия пуста
    public let mood: ChordMood?               // nil, если прогрессия пуста
}

public struct Progression: Hashable, Sendable {
    public static let maxLength = 16
    public private(set) var key: Key
    public private(set) var chords: [DiatonicChord]
    public init(key: Key)                         // пустая
    public var isFull: Bool                       // chords.count == maxLength
    public mutating func append(_ chord: DiatonicChord)  // ничего не делает, если полна
    public mutating func removeLast()             // ничего не делает, если пуста
    public mutating func removeAll()
    public mutating func changeKey(to key: Key)
    public var suggestions: [ChordSuggestion]
}
```

## Правила
1. `append` добавляет аккорд как есть, вариант тоже: `Cmaj7` остаётся `Cmaj7`. Повтор аккорда разрешён.
2. `changeKey` сохраняет ступени и варианты: аккорд становится аккордом той же ступени и того же варианта в новой тональности. Если такого варианта в новой тональности нет, берётся трезвучие этой ступени.
3. `suggestions`:
   - полная прогрессия → `[]`;
   - пустая → 7 трезвучий тональности по порядку ступеней, `strength` и `mood` равны `nil`;
   - иначе → 6 трезвучий тональности, кроме ступени последнего аккорда. Сортировка: `strong`, `possible`, `weak`, внутри — по номеру ступени. `strength = last.transition(to: chord)`.
4. Настроение подсказки (`last` — последний аккорд, `next` — подсказанный). Первое подошедшее:
   1. `next.degree == 1` и `last.function == .dominant` → `.resolution`
   2. `next.function == .dominant` → `.tension`
   3. `next.quality == .major` → `.brighter`
   4. иначе (минор, уменьшённый) → `.darker`

## Критерии приёмки — ожидаемые значения
5. До мажор, после `C` (I):
   | Ступень | Аккорд | Сила | Настроение |
   |---|---|---|---|
   | ii | Dm | strong | darker |
   | IV | F | strong | brighter |
   | V | G | strong | tension |
   | vii° | Bdim | strong | tension |
   | iii | Em | weak | darker |
   | vi | Am | weak | darker |
6. До мажор, после `G` (V): `C` strong resolution, `Em` strong darker, `Am` strong darker, `Dm` possible darker, `F` possible brighter, `Bdim` weak tension.
7. Ля минор, после `Am` (i): `Bdim` strong darker, `Dm` strong darker, `Em` strong tension, `G` strong tension, `C` weak brighter, `F` weak brighter.
8. После варианта (`G7` в до мажоре) подсказки те же, что после `G`.
9. Пустая прогрессия до мажор → `C Dm Em F G Am Bdim`, без силы и настроения.
10. Лимит: 16 `append` → `isFull`, `suggestions == []`; 17-й `append` не меняет `chords`.
11. `removeLast` на пустой прогрессии ничего не ломает; `removeAll` очищает.
12. `changeKey`:
    - до мажор `C G7 Am Fadd9` → соль мажор: `G D7 Em Cadd9`;
    - то же → ля минор: `Am Em7 F Dmadd9`;
    - ля минор `Dsus4` → до мажор: `F` (у F в до мажоре нет sus4).

## Тесты
Тестировщик: `ChordLabCore/Tests/ChordLabCoreTests/ProgressionTests.swift`, Swift Testing, критерии 5–12. Аккорды сравнивать по `name`.

## Файлы
- Новый: `ChordLabCore/Sources/ChordLabCore/Progression.swift`
- Не трогать: `Key.swift` (правила переходов остаются как есть), `ChordLab/`, тесты (писатель)

## Вне задачи
Экран, проигрывание, сохранение, тексты подсказок на русском и английском — это следующие задачи.
