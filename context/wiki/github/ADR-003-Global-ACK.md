# ADR-003 — Global acknowledgement delivery

[Русский](ADR-003-Global-ACK-RU)

## Context
The final COMPLETE can come from a different node than the initiator. DATA edges do not define the ACK return path.

## Decision
BEGIN (0x07) carries TopologyID and NodeID (uint16 BE), followed by RootID and MessageID (16 bytes each). Length including opcode is 37. TcpServer stores RootID → {NodeID, TopologyID} and resolves the PID through the node registry. Acker reports completion; TcpConnection sends 0x09 with RootID (length 17 including opcode). The Go generator waits for ACK before its next BEGIN.

## Rationale
Two keyed lookups keep completion detection separate from addressing and avoid a reverse PID lookup.

## Consequences
The old BEGIN is wire-incompatible. RootID must currently be globally unique. BEGIN identifiers are trusted; origin cleanup and delivery guarantees are not implemented.

## Status
Implemented — verified in a live end-to-end run.
