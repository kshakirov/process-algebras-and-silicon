# ADR-002 — Logical Topology Map

**Project:** GO STORM / Topological Pipeline  
**Status:** Accepted  
**Type:** Retrospective Architecture Decision

## Context

GO STORM consists of logical nodes exchanging data streams. Direct TCP connections between nodes were considered initially, but the working architecture uses a centralized Elixir Relay/Coordinator.

Routing must depend on logical topology rather than physical addresses, TCP connections, or node implementation languages.

## Decision

The topology map is a directed graph of logical nodes.

- A node's logical identity is `(TopologyID, NodeID)`.
- An edge `SourceNodeID → DestinationNodeID` defines an allowed DATA direction.
- The Coordinator owns the map.
- The Relay provides physical delivery but is not a computational node in the graph.
- User payload is relayed without interpretation.

## Validated topology

The current end-to-end experiment is:

```text
Generator (NodeID=1)
        ↓
Parallel Node (NodeID=2)
        ↓
Sink (NodeID=3)
```

```text
Topology 1:
    1 → 2
    2 → 3
```

Before the Parallel Node was introduced, the minimal `1 → 2` path was validated independently.

## Registration and routing

A node opens an outgoing persistent TCP connection to the Coordinator and sends `REGISTER(TopologyID, NodeID)`.

The Coordinator binds the logical identity to the process serving the active connection. On DATA reception it:

1. identifies the sender through the registered connection;
2. resolves the outgoing topology edge;
3. finds the destination's active connection;
4. relays the complete DATA frame without modifying its payload.

DATA does not carry a physical destination address.

## Invariants

- Topology is logical, not network-level.
- `NodeID` is scoped by `TopologyID`.
- Nodes do not know their neighbours' physical addresses.
- Inter-node DATA passes through the Relay.
- Generator and Sink remain opaque user nodes.
- A Parallel Node is one logical node; its workers are not topology vertices.
- A TCP connection is not a logical graph edge.
- This ADR does not mandate the Elixir map representation.

## Validation

The following live path has been validated:

```text
Go Generator → Elixir Relay → Go Parallel Node → Elixir Relay → Go Sink
```

Prolog accepts a topology description and returns a map; Elixir binds registered connection processes and relays DATA; Go nodes preserve `RootID`, `MessageID`, `ParentID`, and payload across the full path.

## Current implementation limitations

- The Elixir connection table is currently keyed only by `NodeID`, not by `(TopologyID, NodeID)`.
- The current `source → destination` representation supports one destination per source.
- The Relay remains a central participant in data transfer.

These are implementation gaps, not changes to the accepted semantics.

## Deferred decisions

- stream branching and merging;
- dynamic topology updates;
- reconnection and re-registration;
- durable message storage;
- delivery and retry guarantees;
- Relay distribution or replication.

## Consequences

**Benefits:** computation is decoupled from networking; routing is centralized in the Coordinator; the logical graph is independent of implementation language and physical placement.

**Limitations:** the Relay is a potential bottleneck and failure point; the current implementation does not yet fully isolate multiple TopologyIDs.

The next decision will specify node registration and the binding of `(TopologyID, NodeID)` to a TCP connection process.
