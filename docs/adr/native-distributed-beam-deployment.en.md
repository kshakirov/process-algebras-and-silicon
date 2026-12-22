# ADR — Native Distributed BEAM and Deployment

[Русская версия](native-distributed-beam-deployment.ru.md)

**Status:** Accepted; implementation in progress  
**Identifier:** Intentionally unassigned pending reconciliation with the existing ADR sequence.

## Context

The system combines Prolog planning, Elixir/BEAM coordination, and Go computation. The BEAM platform provides native distribution and OTP lifecycle mechanisms that can cover much of the required coordination without another infrastructure layer.

## Decision

Use standard Erlang/OTP mechanisms for BEAM distribution and deployment:

| Mechanism | Application |
| --- | --- |
| Distributed Erlang | Communication between peer BEAM nodes. |
| Remote PIDs and messaging | Addressing and messaging remote processes. |
| Remote spawn | Creating control processes on target BEAM nodes. |
| Node monitoring | Observing BEAM node availability. |
| Process monitoring | Observing control-process lifecycle. |
| Erlang Port | Starting a local Go executable and exchanging configuration, output, and exit status. |
| OTP supervision | Managing component lifecycles and restart policy. |

Implementation proceeds in this order:

1. Start and monitor a local Go executable.
2. Start and monitor it remotely.
3. Store binary artifacts.
4. Deliver artifacts to target hosts.
5. Execute the deployment plan received from Prolog.

## Rationale

Native OTP mechanisms already provide process addressing, messaging, monitoring, and supervision across BEAM nodes. Erlang Ports provide the local process boundary for Go. Custom infrastructure is introduced only when application-specific semantics require it.

## Consequences

- Prolog defines the deployment plan; BEAM executes it; Go performs user computations.
- BEAM nodes remain peers. A dedicated master or coordinator is deferred until requirements demonstrate a need.
- Node naming, cookies, distribution ports, and remote-spawn trust must be configured as part of deployment.
- Artifact storage and delivery remain separate implementation steps; an Erlang Port starts a local executable, not a remote one.

## Status

Accepted; implementation is in progress, beginning with local Go process supervision and monitoring.
