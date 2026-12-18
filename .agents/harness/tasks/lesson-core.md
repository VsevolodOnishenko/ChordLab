# Задание: модель урока в ядре

Ветка: `feature/lesson-core` (от `main`)

Модель / reasoning: тестировщик Haiku, medium — тесты прямо следуют точным правилам ниже; писатель Sonnet, medium — новая модель, хоть и без UI.

## Цель
Ядро для уроков по методу владельца: урок — последовательность из 4 аккордов; упражнение крутится по кругу «играем 2 × 4 доли → отдых 1 такт» до остановки. Здесь только модель и её тесты; экран и раздел в секвенсоре — следующие задачи.

## Критерии приёмки
Новый файл `ChordLabCore/Sources/ChordLabCore/Lesson.swift`.

1. Урок:
   ```swift
   /// Four chords of a key to practise, in the order they are played.
   public struct Lesson: Hashable, Identifiable, Sendable {
       public let id: String          // "c-major-1-5-6-4"
       public let key: Key
       public let degrees: [Int]      // [1, 5, 6, 4]
       public let isFree: Bool
       public var chords: [DiatonicChord] { get }   // triads of key by degree
       public var exercises: [LessonExercise] { get }
       /// Built-in lessons: C major I V vi IV (free), G major I V vi IV, A minor i VI III VII.
       public static let all: [Lesson]
   }
   ```
   `id` — `"<tonic-name lowercase>-<mode>-<degrees через '-'>"`, например `"c-major-1-5-6-4"`, `"a-minor-1-6-3-7"`, `"g-major-1-5-6-4"`. Бесплатный только первый.
2. `Lesson.all[0].chords` по именам: C G Am F; `[1]`: G D Em C; `[2]`: Am F C G.
3. Упражнения урока по порядку:
   ```swift
   public enum LessonExercise: Hashable, Sendable {
       case chord(Int)          // index into lesson.chords
       case pair(Int, Int)      // from index, to index
       case whole
   }
   ```
   Сначала `.chord(i)` для каждого индекса 0..<4, потом пары соседей по кругу `.pair(0,1)`, `.pair(1,2)`, `.pair(2,3)`, `.pair(3,0)`, потом `.whole`. Итого 9.
4. Шаг — одна доля метронома:
   ```swift
   public enum LessonBeat: Hashable, Sendable {
       /// Strum the chord: `round` 1 or 2, `count` 1...4.
       case play(chord: Int, round: Int, count: Int)
       /// Hand on the knee; `count` 1...4; `next` is the chord to place after resting.
       case rest(count: Int, next: Int)
   }
   extension Lesson {
       /// One loop of the exercise, beat by beat; the screen repeats it until stopped.
       public func beats(of exercise: LessonExercise) -> [LessonBeat]
   }
   ```
   - `.chord(i)`: 8 долей `play(i, round 1, count 1…4)`, `play(i, round 2, count 1…4)`, потом 4 доли `rest(count 1…4, next: i)`. Всего 12.
   - `.pair(a, b)`: блок `a` (8 play + 4 rest с `next: b`), потом блок `b` (8 play + 4 rest с `next: a`). Всего 24.
   - `.whole`: для каждого аккорда по порядку 8 долей play (2 круга по 4), без отдыха. Всего 32.
   - Индексы вне 0..<4 в `.chord`/`.pair` — пустой массив.
5. Тип и все публичные члены с `///`-комментариями, как остальное ядро.

## Файлы
- Писатель: `ChordLabCore/Sources/ChordLabCore/Lesson.swift` (новый).
- Тестировщик: `ChordLabCore/Tests/ChordLabCoreTests/LessonTests.swift` (Swift Testing).
- Нельзя: всё остальное.

## Контекст
`Key`, `Key.diatonicChords`, `DiatonicChord.name`, `Key.noteNames` — `ChordLabCore/Sources/ChordLabCore/Key.swift`.

## Вне задачи
Экран урока, метроном/таймер, раздел в секвенсоре, Pro-замки в UI, уроки по своей прогрессии.
