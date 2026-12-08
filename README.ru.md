# Process Algebras and Silicon

[English](README.md)

Elixir/BEAM-компонент GO STORM — распределённой вычислительной системы на основе исполняемых топологий. Он регистрирует узлы, маршрутизирует данные по логическим рёбрам, отслеживает завершение вычислений и возвращает глобальное подтверждение инициатору.

| Компонент | Роль |
|---|---|
| [Herbrand Orchestrator](https://github.com/kshakirov/herbrand-orchestrator) · Prolog | Описывает логические топологии и выполняет логический вывод о них. |
| Process Algebras and Silicon · Elixir/BEAM | Координирует узлы, маршрутизирует сообщения и отслеживает завершение. |
| [Topological Pipeline](https://github.com/kshakirov/topological-pipeline) · Go | Исполняет вычислительные узлы и обрабатывает потоки данных. |

Дальше — [карта компонентов](docs/architecture/components.ru.md), [инженерные решения](docs/adr/) и [русская главная Wiki](https://github.com/kshakirov/process-algebras-and-silicon/wiki/Home-RU).

Исходная работа по алгебрам процессов, формальной верификации и аппаратным моделям памяти остаётся частью проекта. См. [Исследования](https://github.com/kshakirov/process-algebras-and-silicon/wiki/Research-RU).
