# Architecture

[Русская версия](Architecture-RU)

- [Functional and Component Architecture](Functional-Component-Architecture)

Current validated path:

```text
Go Generator → Elixir Relay → Go Parallel Node → Elixir Relay → Go Sink
```

Elixir accepts persistent TCP connections, binds registered nodes to connection processes, and relays DATA using topology information returned by Prolog. See [ADR-002](ADR-002-Logical-Topology-Map) for the decision and current routing limitations.

End-to-end GLOBAL_ACK has been verified: BEGIN declares the origin, Acker detects completion, TcpServer resolves the origin connection, and TcpConnection sends frame 0x09. See [ADR-003](ADR-003-Global-ACK).
