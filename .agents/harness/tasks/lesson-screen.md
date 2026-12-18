# Задание: уроки в секвенсоре — список, упражнения, экран тренировки

Ветка: `feature/lesson-screen` (от `feature/secondary-dominants` + влит `feature/lesson-core`: есть `Lesson`, `isPro`, `ProSheet`)

Модель / reasoning: тестировщик Sonnet, medium — UI-тесты с ожиданием по времени; писатель Sonnet, high — три экрана и цикл воспроизведения по долям (повтор паттерна из секвенсора, но с таймером и остановкой).

## Цель
Метод владельца в приложении: из секвенсора открываются «Уроки»; в уроке выбираешь упражнение (аккорд, пару или всю последовательность), и экран ведёт по кругу: «играй 2 × 4 доли» под метроном → «рука на ногу, отдых 1 такт» → снова, пока не нажмёшь «Стоп» или не кончится таймер. Первый урок бесплатный, остальные — Pro.

## Критерии приёмки

### Вход и список уроков
1. В панели секвенсора (`SequencerView`, `.topBarLeading`) кнопка-ссылка с `Label("Lessons", systemImage: "graduationcap")`, ведёт push-переходом на `LessonListView`.
2. `LessonListView`: заголовок «Lessons», строка на каждый `Lesson.all`: имена аккордов через пробел (крупно) и тональность («C major») ниже. Доступность строки: label `"C G Am F, C major"`; у закрытой — value `"Pro"` и иконка `lock.fill`, приглушена (opacity ~0.5).
3. Закрыт = `!lesson.isFree && !isPro` (`@AppStorage("isPro")`). Нажатие на закрытый урок открывает `ProSheet` (уже есть в `SecondaryDominantCard.swift`), на открытый — push на `LessonView`.

### Упражнения урока
4. `LessonView`: заголовок — имена аккордов урока («C G Am F»), список `lesson.exercises` в трёх секциях: «One chord» (`.chord`), «Changes» (`.pair`), «All together» (`.whole`). Подписи строк: `.chord(i)` → имя аккорда «G»; `.pair(a,b)` → «G → Am»; `.whole` → «C G Am F». Нажатие — push на `ExerciseView(lesson:exercise:)`. Подзаголовок секции/футер не нужен.

### Экран тренировки (`ExerciseView`)
5. Сверху крупно аккорд, который сейчас ставить/играть: на `play` — `chords[chord]`, на `rest` — `chords[next]` (на отдыхе показываем, какой аккорд поставить следующим). До старта — первый аккорд упражнения.
6. Под ним инструмент по настройке `@AppStorage("instrument")`: `KeyboardView(midiNotes:noteNames:)` или `FretboardView` с аппликатурами показанного аккорда (своя `@State` для индекса аппликатуры, сброс при смене аккорда).
7. Строка состояния и счёт:
   - на `play`: текст «Strum» (на пианино — «Play»), «Round 1 of 2» / «Round 2 of 2», и 4 кружка счёта 1–4 с подсветкой текущей доли (`studioAccent`);
   - на `rest`: текст «Hand on your knee», «Next: G», те же 4 кружка с подсветкой доли отдыха, но приглушённой (`studioSecondaryText`);
   - до старта и после стопа: «Press Start», кружки без подсветки.
   Один элемент доступности для этого блока: label `"Beat"`, value — `"Stopped"` / `"Round 1, count 3"` / `"Rest, count 2, next G"`.
8. Управление внизу:
   - кнопка `Start`/`Stop` (label меняется), одна;
   - темп: `Stepper` «Tempo», 40…200 шаг 5, отдельная настройка `@AppStorage("lessonTempo") = 60`, подпись и accessibilityValue «60 BPM»;
   - таймер: `Picker("Timer", …)` меню с вариантами «No limit», «2 min», «5 min», «10 min», `@AppStorage("lessonMinutes") = 0` (0 = без лимита); во время игры с лимитом — оставшееся время «4:59» (`monospacedDigit`).
9. Воспроизведение: `Task` с `ContinuousClock` и дедлайнами, как `SequencerView.play()` (`ChordLab/SequencerView.swift:201`). Шаги — `lesson.beats(of: exercise)` по кругу. На каждую долю щелчок метронома `player.click(accent: count == 1)` — и на `play`, и на `rest`. Аккорд приложение не играет: играет пользователь. Темп перечитывается каждую долю. Таймер: при старте запоминается дедлайн, по его наступлении — стоп. Стоп также при уходе с экрана (`onDisappear`) и при уходе приложения в фон (`scenePhase != .active`).
10. Все экраны в стиле «Студия»: фон `studioBackground`, карточки/строки `studioCard`, акцент `studioAccent` — как `SettingsView`/`SavedProgressionsView`.
11. Все новые строки — в `Localizable.xcstrings` с ru (Lessons → Уроки, One chord → Один аккорд, Changes → Переходы, All together → Всё вместе, Strum → Бейте вниз, Play → Играйте, Round %lld of 2 → Круг %lld из 2, Hand on your knee → Рука на ногу, Next: %@ → Дальше: %@, Press Start → Нажмите «Старт», Start → Старт, Stop → Стоп (если ещё нет), Timer → Таймер, No limit → Без лимита, %lld min → %lld мин, Beat → Доля, значения доступности тоже). Python: `json.dump(indent=2, ensure_ascii=False)` + перевод строки в конце.

## UI-тесты (тестировщик, класс `LessonUITests`)
- Секвенсор → «Lessons» → есть строка «C G Am F, C major» без value «Pro»; строка «G D Em C, G major» с value «Pro»; нажатие на неё открывает навбар «Pro», «Done» закрывает.
- С `-isPro YES`: строка G D Em C без «Pro», открывается её `LessonView` (навбар «G D Em C»).
- Бесплатный урок → `LessonView` → есть «G», «G → Am», «C G Am F» (строка упражнения) → нажатие «G» → `ExerciseView`: элемент «Beat» со value «Stopped»; «Start» → value начинается с «Round 1» (подождать до 3 с); кнопка теперь «Stop»; нажатие → value снова «Stopped».
- Отдых: запуск с `-lessonTempo 200` (+ обычные аргументы), упражнение «G», Start → в течение 10 с value начинается с «Rest» и содержит «next G».
- Таймер: picker «Timer» есть, выбор «2 min» → во время игры виден текст, начинающийся с «1:» или «2:».
Не полагаться на точное время одной доли; ждать по предикатам (`waitForExistence`/`XCTNSPredicateExpectation`).

## Файлы
- Писатель: `ChordLab/SequencerView.swift` (только кнопка в toolbar), новые `ChordLab/LessonListView.swift`, `ChordLab/LessonView.swift`, `ChordLab/ExerciseView.swift`, `ChordLab/Localizable.xcstrings`. Можно поднять `ProSheet` в отдельный файл, если удобнее.
- Тестировщик: `ChordLabUITests/LessonUITests.swift`.
- Нельзя: ядро, тесты (писателю), остальное.

## Вне задачи
Урок по своей прогрессии, звук аккорда, распознавание игры микрофоном, сохранение прогресса, StoreKit.
