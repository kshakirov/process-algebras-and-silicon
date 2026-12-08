
# Process Algebras and Silicon

[Русская версия](README.ru.md)

The Elixir/BEAM component of GO STORM, a distributed computing system built around executable topologies. This component registers nodes, routes data along logical topology edges, tracks computation completion, and returns global acknowledgements to the initiating node.

| Component | Role |
|---|---|
| [Herbrand Orchestrator](https://github.com/kshakirov/herbrand-orchestrator) · Prolog | Describes and reasons about logical topologies. |
| Process Algebras and Silicon · Elixir/BEAM | Coordinates nodes, routes messages, and tracks completion. |
| [Topological Pipeline](https://github.com/kshakirov/topological-pipeline) · Go | Runs computational nodes and processes data streams. |

Start with the [component architecture](docs/architecture/components.en.md), the [engineering decisions](docs/adr/), or the [GitHub Wiki](https://github.com/kshakirov/process-algebras-and-silicon/wiki).

The original research on process algebras, formal verification, and hardware memory models remains part of the project. See [Research](https://github.com/kshakirov/process-algebras-and-silicon/wiki/Research).
