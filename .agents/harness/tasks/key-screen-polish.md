# Задание: снятие выбора, кнопка параллельной тональности, иконка метронома

Ветка: `feature/key-screen-polish`

## Цель
Три мелочи из UX-аудита.

## Критерии приёмки
1. **Снятие выбора** (`ChordLab/KeyView.swift`). Нажатие на карточку уже выбранного аккорда снимает выбор: `selectedDegree = nil`, `selectedVariant = nil`. Клавиатура/гриф пустые, снова видна подсказка «Tap a chord to hear it and see where it can go». Звук при снятии не играет. Нажатие на другую карточку работает как сейчас. Кнопки вариантов (maj7 и т. п.) работают как сейчас.
2. **Кнопка параллельной тональности** (`KeyView.swift`).
   - Кнопка в панели навигации: `Label(relativeTitle, systemImage: "arrow.left.arrow.right")` со стилем `.titleAndIcon`, чтобы были видны и иконка, и текст. Accessibility label остаётся «A minor» (существующий тест нажимает `buttons["A minor"]`).
   - `accessibilityHint`: «Switches to the relative key with the same chords / Переключает на параллельную тональность с теми же аккордами».
   - Если текст и иконка не помещаются в панели на iPhone 17 в обычном размере шрифта — сказать ревьюеру, не урезать самому.
3. **Легенда** (`ChordLab/LegendView.swift`). Новая секция в конце: заголовок «Relative key / Параллельная тональность», текст «The ⇄ button switches to the relative key: the same seven chords with a different home. C major ↔ A minor. / Кнопка ⇄ переключает на параллельную тональность: те же семь аккордов, но другой дом. До мажор ↔ ля минор.» (в русском переводе можно «C мажор ↔ A минор», как в приложении).
4. **Иконка метронома** (`ChordLab/SequencerView.swift`, `MetronomeToggleStyle`). Размер иконки фиксированный и не растёт с Dynamic Type (например, `.font(.system(size: 17))` или ограничение `dynamicTypeSize` у иконки). Кружок остаётся 44×44. На крупном шрифте иконка не упирается в края.
5. Новые строки — в `Localizable.xcstrings` с русским переводом (`translated`), каталог не переформатировать, перевод строки в конце файла сохранить.

## Тесты
Тестировщик:
- `ChordLabUITests/KeyScreenPolishUITests.swift`:
  - нажать «C» → карточка выбрана, подсказки нет → нажать «C» ещё раз → карточка не выбрана (`isSelected == false`), подсказка «Tap a chord to hear it and see where it can go» снова есть;
  - выбрать «C», затем «G» → выбран G (не снятие);
  - кнопка «A minor» в панели навигации имеет hint/существует и по-прежнему переключает на «A minor» (заголовок);
  - легенда: открыть «How to read» → есть заголовок «Relative key».
- Размер иконки метронома ревьюер смотрит в симуляторе на accessibility-large.

## Файлы
- Менять: `ChordLab/KeyView.swift`, `ChordLab/LegendView.swift`, `ChordLab/SequencerView.swift`, `ChordLab/Localizable.xcstrings`.
- Не трогать: `ChordLabCore/`, тесты (писатель), проект, `SettingsView.swift`, `TunerView.swift`.

## Вне задачи
Переключатель инструмента на экране аккордов, настройки, тюнер.
