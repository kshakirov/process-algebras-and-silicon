# Architecture

[Русская версия](Architecture-RU)

Current validated path:

```text
Go Generator → Elixir Relay → Go Parallel Node → Elixir Relay → Go Sink
```

Elixir accepts persistent TCP connections, binds registered nodes to connection processes, and relays DATA using topology information returned by Prolog. See [ADR-002](ADR-002-Logical-Topology-Map) for the decision and current routing limitations.

The BEAM Acker accepts BEGIN (0x07) and COMPLETE (0x08). The live run confirmed completion inside Acker; sending GLOBAL_ACK (0x09) back to Go is still pending.
