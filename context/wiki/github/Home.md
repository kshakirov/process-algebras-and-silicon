# Process Algebras and Silicon

[Русская версия](Home-RU)

Process Algebras and Silicon is the Elixir/BEAM component of a distributed computing system we are building to explore how formal models of processes and causality can become executable topologies.

| Component | Responsibility |
|---|---|
| [Herbrand Orchestrator](https://github.com/kshakirov/herbrand-orchestrator) · Prolog | Describes and reasons about logical topologies. |
| [Process Algebras and Silicon](https://github.com/kshakirov/process-algebras-and-silicon) · Elixir/BEAM | Registers nodes, routes messages, and tracks when distributed computations complete. |
| [Topological Pipeline](https://github.com/kshakirov/topological-pipeline) · Go | Runs computational nodes and processes data streams in parallel. |

This Wiki focuses on the Elixir/BEAM component. Start with [Architecture](Architecture), [Engineering Decisions](Engineering-Decisions), or [Research](Research).
