# Задание: визуальный стиль «Студия»

Ветка: `feature/studio-style`

## Цель
У приложения появляется свой стиль «Студия»: тёплый тёмный и кремовый светлый варианты, янтарный акцент, клавиши цвета слоновой кости. Работает с настройкой темы.

## Палитра (светлая / тёмная)

| Цвет | Светлая | Тёмная | Где |
|---|---|---|---|
| StudioBackground | #F4EEE4 | #1A1714 | фон экранов |
| StudioCard | #FFFAF2 | #26211C | карточки, строки `Form` |
| StudioLine | #DDD2C2 | #3A322A | рамки карточек, обводка клавиш |
| StudioText | #2A231C | #F3EDE4 | основной текст карточек |
| StudioSecondaryText | #7D6F5E | #A89A88 | ступень, ноты в карточке |
| StudioAccent | #BA7517 | #EF9F27 | акцент (`.tint`), рамка выбранной карточки |
| StudioWhiteKey | #FFFDF8 | #EFE7D6 | белые клавиши |
| StudioBlackKey | #2A231C | #1A1714 | чёрные клавиши |
| StudioKeyHighlight | #EF9F27 | #EF9F27 | нажатые клавиши (белые и чёрные) |
| FunctionTonic | #0F6E56 | #5DCAA5 | «Дом» |
| FunctionSubdominant | #185FA5 | #85B7EB | «Прогулка» |
| FunctionDominant | #993C1D | #F0997B | «Напряжение» |

## Критерии приёмки
1. Все 12 цветов из таблицы лежат в каталоге ресурсов, у каждого светлый и тёмный вариант (appearance `luminosity: dark`), sRGB.
2. Фон всех трёх вкладок — StudioBackground. На «Настройках» строки `Form` — StudioCard (`.scrollContentBackground(.hidden)` + `.listRowBackground`).
3. Акцент приложения — StudioAccent: `.tint` на `TabView` в `ChordLabApp.swift`. Таббар, пикер тоники, кнопка параллельной тональности и переключатель в настройках берут его сами.
4. Карточка аккорда: фон StudioCard, рамка 0.5 pt StudioLine, у выбранной — рамка 3 pt StudioAccent. Текст StudioText / StudioSecondaryText. Кружок функции — цвет функции из палитры.
5. Клавиатура: белые клавиши StudioWhiteKey с обводкой StudioLine, чёрные StudioBlackKey, нажатые StudioKeyHighlight.
6. Значки переходов (зелёный / жёлтый / красный) не меняются.
7. Тема «Как в системе», «Светлая», «Тёмная» по-прежнему переключает варианты палитры.

## Файлы
- Новые:
  - `ChordLab/Assets.xcassets/Contents.json` и по папке `<Имя>.colorset/Contents.json` на каждый цвет таблицы. Проект подхватывает каталог из папки сам.
  - `ChordLab/Color+Studio.swift` — `extension Color` со `static let` на каждый цвет: `Color("StudioBackground")` и т. д. Имена в одном месте, в остальном коде только `.studioBackground` и т. п.
- Можно менять: `ChordLabApp.swift`, `KeyView.swift`, `ChordCard.swift`, `KeyboardView.swift`, `HarmonicFunction+Display.swift`, `SettingsView.swift`, `TunerView.swift`
- Не трогать: `project.pbxproj`, `TransitionStrength+Display.swift`, `ChordLabCore/`

## Контекст
- Сейчас цвета функций: `HarmonicFunction+Display.swift:13`, карточка: `ChordCard.swift`, клавиши: `KeyboardView.swift:19–31` (`.white`, `.black`, `.accentColor`).
- Без `UIAppearance` и UIKit. Сегментный переключатель лада и крупный заголовок навигации остаются системными.
- У новых типов короткий `///`-комментарий.

## Вне задачи
Иконка приложения, шрифты, анимации, цвета значков переходов, пользовательский переключатель лада.
