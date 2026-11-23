# ADR-002 — Logical Topology Map

**Project:** GO STORM / Topological Pipeline  
**Status:** Accepted  
**Type:** Retrospective Architecture Decision

## Decision

The topology map is a directed graph of logical nodes. A node is identified by `(TopologyID, NodeID)`, and an edge `SourceNodeID → DestinationNodeID` defines an allowed DATA direction. The Coordinator owns the map; the Relay performs physical delivery but is not a computational vertex.

## Validated topology

```text
Topology 1:
    Generator (1) → Parallel Node (2) → Sink (3)
```

The live path `Go Generator → Elixir Relay → Go Parallel Node → Elixir Relay → Go Sink` has been validated. Prolog returns the topology map, Elixir binds registered connection processes, and DATA is relayed without interpreting user payload.

## Invariants

- Topology is logical, not network-level.
- `NodeID` is scoped by `TopologyID`.
- Nodes do not know their neighbours' physical addresses.
- A Parallel Node's workers are internal and are not graph vertices.
- A TCP connection is not a logical edge.
- The Elixir storage representation remains an implementation choice.

## Current limitations

- Connections are currently keyed only by `NodeID`, not by `(TopologyID, NodeID)`.
- The current map supports one destination per source.
- Dynamic updates, branching, durable delivery, reconnection, and Relay replication remain deferred.

## Consequences

Routing is decoupled from computation and implementation language. The Relay is also a potential bottleneck and failure point.

The next ADR will define node registration and TCP connection binding.
