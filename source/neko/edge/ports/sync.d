module neko.edge.ports.sync;
import neko.edge.domain.connectivity;

/// Trusted identity/policy adapter. A positive link observation is not trust.
interface SyncAuthority {
    /// Establish fresh peer identity, scope and readiness without exporting application data.
    bool verifyReconnection(NodeScope scope_) @safe;
    /// Re-evaluate authorization for each synchronization attempt.
    bool permitsSync(NodeScope scope_) @safe;
}
/// Scope-bound synchronization adapter: enforce per-record permissions,
/// integrity, durable checkpoints, conflict handling and idempotency externally.
interface SynchronizationPort {
    bool synchronize(NodeScope scope_) @safe;
}
