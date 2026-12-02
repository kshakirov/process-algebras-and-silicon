# Process Algebras and Silicon

[English](Home)

Process Algebras and Silicon — Elixir/BEAM-компонент распределённой вычислительной системы. Мы строим её, чтобы исследовать, как формальные модели процессов и причинности воплощаются в исполняемых топологиях.

| Компонент | Зона ответственности |
|---|---|
| [Herbrand Orchestrator](https://github.com/kshakirov/herbrand-orchestrator) · Prolog | Описывает логические топологии и выполняет логический вывод о них. |
| [Process Algebras and Silicon](https://github.com/kshakirov/process-algebras-and-silicon) · Elixir/BEAM | Регистрирует узлы, маршрутизирует сообщения и отслеживает завершение распределённых вычислений. |
| [Topological Pipeline](https://github.com/kshakirov/topological-pipeline) · Go | Исполняет вычислительные узлы и параллельно обрабатывает потоки данных. |

Эта Wiki посвящена Elixir/BEAM-компоненту. Дальше — [Архитектура](Architecture-RU), [Инженерные решения](Engineering-Decisions-RU) и [Исследования](Research-RU).
