# Functional and Component Architecture

[Русский](Functional-Component-Architecture-RU)

Elixir/BEAM is the coordination layer of GO STORM. Prolog determines the logical topology, Elixir connects nodes and routes messages, and Go executes user computations.

## Current components

A functional subsystem is not necessarily a separate BEAM module or process.

| Function | Component | Responsibilities and state |
|---|---|---|
| Lifecycle | Application | Starts the main components under an OTP supervisor using `one_for_one`. |
| Coordination and topology | TcpServer | Owns the node registry `{NodeID, TopologyID} → PID`, edge maps by TopologyID, and origin registry `RootID → {NodeID, TopologyID}`. Links connection processes and resolves the GLOBAL_ACK recipient. |
| TCP transport | TcpConnection | One BEAM process per connection. Owns the socket, receive buffer, and next-hop PID. Extracts frames, dispatches commands, relays DATA, passes BEGIN and COMPLETE to Acker, and writes GLOBAL_ACK to the socket. |
| Completion tracking | Acker | Owns `RootID → set of pending MessageIDs`. BEGIN opens a computation; COMPLETE closes a message and records its children. Acker reports completion without knowing about topology, sockets, or hosts. |
| Prolog integration | OrchestratorClient | Owns the TCP connection to Prolog, forwards topology descriptions, and passes returned edge maps to TcpServer. |

DATA follows topology edges. GLOBAL_ACK returns to the initiator through the origin and connection registries, independently of those edges.

## Planned capabilities

Discover cluster resources and send snapshots to Prolog; coordinate across BEAM nodes; start, stop, and monitor Go processes; apply Prolog scheduling decisions. Module names are deferred until implementation.

## Research components

`Scheduler` and `Scheduler.Core` study predicate execution over facts and are not part of the working GO STORM pipeline.

## Maintaining this map

Update this map when components, responsibilities, or state ownership change. Keep decision rationale in ADRs, open research in Research, and active work in Issues.
