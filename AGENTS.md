# ChordLab — правила для агентов

Общие правила для Codex и Claude Code.

## Общение
- Отвечай по-русски.

## Порядок работы
- Ничего не меняй, пока пользователь явно не попросит. Сначала осмотрись и предложи план.
- Изменения делай минимальным diff и проверяй результат.
- В конце перечисли изменённые файлы и как проверял.
- Никаких destructive-команд.

## Проверка
Команды запускай из корня репозитория.

- Изменил `ChordLabCore/`: прогони тесты.
  ```bash
  swift test --package-path ChordLabCore
  ```
- Изменил `ChordLab/` или Xcode-проект: собери приложение. Сборка прошла, если код выхода 0 и в выводе нет строк с `error:` и `warning:`. Строку `IDERunDestination: Supported platforms ... is empty` xcodebuild печатает всегда, её пропускай.
  ```bash
  xcodebuild -project ChordLab.xcodeproj -scheme ChordLab -destination 'generic/platform=iOS Simulator' -quiet build
  ```
- Изменил экран: запусти приложение в симуляторе iPhone и посмотри на результат. Звук на слух проверяет пользователь.
- UI-тесты гоняет GitHub Actions (`.github/workflows/check.yml`, тот же `scripts/check.sh --ui`) при пуше. Локально UI-тесты не гоняй; исключение — разбор упавшего в облаке теста, и тогда только нужный класс (`-only-testing:ChordLabUITests/<Класс>`). Ветку перед вливанием пушь в `origin` и дождись зелёного прогона; `main` пушь только после того, как пользователь согласовал вливание.

## Skills
Skills лежат в `.agents/skills/<имя>/`. Перед задачей, которая подходит под skill, прочитай его SKILL.md.

- SwiftUI → swiftui-pro; производительность SwiftUI → swiftui-performance-audit
- Конкурентность → swift-concurrency
- Тесты → swift-testing-expert
- Дизайн API → swift-api-design-guidelines-skill
- Браузер → playwright
- Тексты → stop-slop

Для любого кода действует ponytail: минимальное законченное решение без лишних абстракций и зависимостей.
