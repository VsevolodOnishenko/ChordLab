# ChordLab — правила для агентов

Общие правила для Codex и Claude Code.

## Общение
- Отвечай по-русски.

## Порядок работы
- Ничего не меняй, пока пользователь явно не попросит. Сначала осмотрись и предложи план.
- Изменения делай минимальным diff и проверяй результат.
- В конце перечисли изменённые файлы и как проверял.
- Никаких destructive-команд.

## Skills
Skills лежат в `.agents/skills/<имя>/`. Перед задачей, которая подходит под skill, прочитай его SKILL.md.

- SwiftUI → swiftui-pro; производительность SwiftUI → swiftui-performance-audit
- Конкурентность → swift-concurrency
- Тесты → swift-testing-expert
- Дизайн API → swift-api-design-guidelines-skill
- Браузер → playwright
- Тексты → stop-slop

Для любого кода действует ponytail: минимальное законченное решение без лишних абстракций и зависимостей.
