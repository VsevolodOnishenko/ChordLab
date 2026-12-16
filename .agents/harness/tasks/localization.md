# Задание: локализация на английский и русский

Ветка: `feature/localization`

## Цель
Приложение говорит на языке iPhone: английский или русский. Для любого другого языка — английский. Язык выбирается средствами iOS (системный язык или Настройки iOS → ChordLab → Язык). В настройках приложения строка «Язык» открывает этот экран.

## Таблица строк
Ключ — английский текст (он же базовый язык). Русский — перевод.

| Где | English (ключ) | Русский |
|---|---|---|
| Вкладки | Chords / Tuner / Settings | Аккорды / Тюнер / Настройки |
| KeyView | Tonic (пикер) / Mode (пикер) | Тоника / Лад |
| ScaleMode.title | major / minor | мажор / минор |
| HarmonicFunction.title | Tonic / Subdominant / Dominant | Дом / Прогулка / Напряжение |
| TransitionStrength.title | Natural transition / Possible transition / Weak transition | Естественный переход / Возможный переход / Слабый переход |
| KeyboardView (VoiceOver) | Keyboard / No chord selected | Клавиатура / Аккорд не выбран |
| Настройки: секции | Appearance / Sound / Tuner / Language | Оформление / Звук / Тюнер / Язык |
| Настройки: тема | Theme; System / Light / Dark | Тема; Как в системе / Светлая / Тёмная |
| Настройки: звук | Play chord on tap | Проигрывать аккорд при нажатии |
| Настройки: A4 | A4: %lld Hz | Ля первой октавы: %lld Гц |
| Настройки: язык | Language (строка); Opens ChordLab in iOS Settings. (подпись секции) | Язык; Откроется ChordLab в Настройках iOS. |
| Тюнер: нет доступа | No Microphone Access / Allow access in iOS Settings to tune your instrument. / Open Settings | Нет доступа к микрофону / Разрешите доступ в Настройках iOS, чтобы настраивать инструмент. / Открыть настройки |
| Тюнер: показания | Play a note / In tune / %@ Hz / A4 = %lld Hz | Сыграйте ноту / Точно / %@ Гц / A4 = %lld Гц |
| Тюнер: VoiceOver | %@, in tune / %@, %lld cents sharp / %@, %lld cents flat | %@, точно / %@, выше на %lld цент… / %@, ниже на %lld цент… |
| Info.plist | ChordLab listens to your instrument to show how well it’s tuned. | ChordLab слушает инструмент, чтобы показать, насколько точно он настроен. |

## Критерии приёмки
1. Новый каталог `ChordLab/Localizable.xcstrings`: исходный язык `en`, у каждой строки из таблицы есть перевод `ru` в состоянии `translated`. Других ключей нет (например, `%@ %@` из составных заголовков — составной заголовок собирай строкой, а не `LocalizedStringKey`).
2. VoiceOver-фразы с центами — через вариации множественного числа в каталоге: en — one/other (1 cent, 2 cents), ru — one/few/many/other (1 цент, 2 цента, 5 центов, 21 цент). Ручная функция `centsWord` удалена.
3. Новый `ChordLab/InfoPlist.xcstrings`: `NSMicrophoneUsageDescription` на en и ru. В `project.pbxproj` значение `INFOPLIST_KEY_NSMicrophoneUsageDescription` — английский текст.
4. `project.pbxproj`: в `knownRegions` добавлен `ru`. Больше в нём ничего не менять, кроме пункта 3.
5. Частота в тюнере форматируется по текущей локали (убрать `Locale(identifier: "ru_RU")`): «440.0 Hz» на английском, «440,0 Гц» на русском.
6. Строки, которые возвращаются из свойств `title` (не прямо в `Text`), — через `String(localized:)`.
7. Настройки: секция «Language / Язык» со строкой «Language / Язык», справа название текущего языка приложения на этом языке (`English` / `Русский`), по нажатию открывается `UIApplication.openSettingsURLString`. Подпись секции из таблицы.
8. На устройстве с английским весь интерфейс на английском, с русским — на русском, с любым другим (например, немецким) — на английском. Названия нот и аккордов (C#m, Bb) не переводятся.

## Файлы
- Новые: `ChordLab/Localizable.xcstrings`, `ChordLab/InfoPlist.xcstrings`
- Можно менять: все `.swift` в `ChordLab/` со строками из таблицы, `ChordLab.xcodeproj/project.pbxproj` (только пункты 3 и 4)
- Не трогать: `ChordLabCore/`

## Контекст
- Строки сейчас в: `ChordLabApp.swift`, `KeyView.swift`, `ScaleMode+Title.swift`, `HarmonicFunction+Display.swift`, `TransitionStrength+Display.swift`, `KeyboardView.swift`, `SettingsView.swift`, `TunerView.swift` (VoiceOver-фразы и `centsWord` — внизу файла).
- Составные заголовки: `KeyView.swift:58` и `:61` — `"\(key.noteNames[0]) \(mode.title)"`.
- `xcodebuild` не дописывает ключи в каталог сам: все ключи из таблицы вносятся в `.xcstrings` вручную, формат JSON как у Xcode (`sourceLanguage`, `strings`, `localizations` → `stringUnit` / `variations.plural`).
- У новых типов короткий `///`-комментарий.

## Вне задачи
Другие языки, переключатель языка внутри приложения, перевод названия приложения, скриншоты App Store.
