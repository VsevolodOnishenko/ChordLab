# Задание: логика тюнера

Ветка: `feature/tuner-core`

## Цель
Чистая логика хроматического тюнера в `ChordLabCore`: по отрезку звука найти основную частоту, по частоте — ближайшую ноту, октаву и отклонение в центах с учётом частоты ноты ля (A4). Микрофон и экран — следующая задача.

## API
```swift
/// Finds the fundamental frequency of a sound.
public struct PitchDetector: Sendable {
    public init(sampleRate: Double)
    /// The fundamental in hertz, or `nil` for silence, noise or a pitch outside 40–2000 Hz.
    public func frequency(of samples: [Float]) -> Double?
}

/// The nearest note to a frequency and how far off it is.
public struct NoteReading: Equatable, Sendable {
    public let pitchClass: PitchClass
    /// Scientific octave: A4 is the A above middle C (C4).
    public let octave: Int
    /// From -50 (inclusive) to +50 (exclusive).
    public let cents: Double
    /// `nil` when `frequency` or `referenceA4` is not positive.
    public init?(frequency: Double, referenceA4: Double = 440)
}
```

## Критерии приёмки
`NoteReading`:
1. 440 Гц → A4, 0 центов; 261.63 → C4; 82.41 → E2; 466.16 → A#4 (`.aSharp`); 41.203 → E1. Центы у этих частот в пределах ±0.1.
2. 445 Гц → A4, +19.56 цента; 435 Гц → A4, −19.78 (±0.05).
3. Ровно на полпути между нотами (A4 · 2^(50/1200)) → A#4, −50: центы всегда в [−50, +50).
4. Смена октавы на C: 246.94 Гц → B3, 261.63 → C4. Частота на 40 центов ниже C4 → C4, −40 (а не B3, +60).
5. `referenceA4: 432`: 432 Гц → A4, 0; 440 Гц → A4, +31.77 (±0.05).
6. Частота или `referenceA4` ≤ 0 → `nil`.

`PitchDetector` (частота дискретизации 44 100 Гц, 4096 отсчётов):
7. Синусоида 41.2, 82.41, 110, 196, 440, 659.26, 987.77 Гц → частота в пределах ±2 цента.
8. Звук с обертонами: 110 Гц с амплитудами гармоник 1, 2, 3 = 0.5, 1.0, 0.7 → 110 Гц ±2 цента, а не 220 (нет ошибки на октаву).
9. Тишина (нули) → `nil`. Очень тихий сигнал (синусоида 440 Гц с амплитудой 0.001) → `nil`.
10. Белый шум амплитудой 0.5 из генератора с фиксированным зерном → `nil`.
11. Выше диапазона — `nil`, а не нота на октаву ниже: синусоиды 2500 и 3000 Гц, а также 2100 Гц с обертонами (амплитуды 0.3, 1.0, 0.6) → `nil`. *(Добавлен на ревью: сейчас детектор возвращает 1250, 1500 и 1050 Гц.)*

## Файлы
- Код: новый `ChordLabCore/Sources/ChordLabCore/Tuner.swift` (только писатель)
- Тесты: новый `ChordLabCore/Tests/ChordLabCoreTests/TunerTests.swift` (только тестировщик)
- Остальное не трогать

## Контекст
- `PitchClass` (`rawValue` — полутоны от C) в `ChordLabCore/Sources/ChordLabCore/Key.swift:2`.
- Алгоритм на выбор писателя; разумный выбор — YIN с параболической интерполяцией. Можно `Accelerate`, сторонних зависимостей нет.
- Сравнение центов в тестах — через разницу `log2` частот × 1200, а не процентами.

## Вне задачи
Микрофон, аудиосессия, экран тюнера, настройка A4 в интерфейсе, сглаживание показаний во времени, названия нот бемолями.
