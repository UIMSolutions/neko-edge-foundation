module neko.edge.application.lifecycle;
import neko.edge.domain.connectivity;
import neko.edge.ports.sync;

/// Single-owner node coordinator, called serially by trusted runtime code.
/// Network callbacks, concurrent use and reentrant adapters are unsupported.
final class EdgeLifecycle {
    private NodeScope scope_;
    private Connectivity current = Connectivity.disconnected;
    private SyncAuthority authority;
    private SynchronizationPort adapter;

    this(NodeScope scope_, SyncAuthority authority, SynchronizationPort adapter) @safe {
        this.scope_ = scope_;
        this.authority = authority;
        this.adapter = adapter;
    }

    Connectivity state() const @safe { return current; }
    void recordLink(LinkHealth health) @safe {
        current = observe(current, health);
    }
    bool completeReconnection() @safe {
        if (current != Connectivity.reconnecting || !scope_.valid || authority is null)
            return false;
        try {
            if (!authority.verifyReconnection(scope_)) return false;
        } catch (Exception) { return false; }
        current = Connectivity.connected;
        return true;
    }
    SyncOutcome syncOnce() @safe {
        if (current != Connectivity.connected || !scope_.valid) return SyncOutcome.blocked;
        if (authority is null) return SyncOutcome.denied;
        try {
            if (!authority.permitsSync(scope_)) return SyncOutcome.denied;
        } catch (Exception) { return SyncOutcome.denied; }
        if (adapter is null) return SyncOutcome.blocked;
        try {
            return adapter.synchronize(scope_) ? SyncOutcome.confirmed : SyncOutcome.indeterminate;
        } catch (Exception) { return SyncOutcome.indeterminate; }
    }
}

version(unittest) {
    private final class TestAuthority : SyncAuthority {
        bool verified, allow, fail;
        bool verifyReconnection(NodeScope scope_) @safe {
            if (fail) throw new Exception("verification unavailable");
            return verified;
        }
        bool permitsSync(NodeScope scope_) @safe {
            if (fail) throw new Exception("policy unavailable");
            return allow;
        }
    }
    private final class TestSync : SynchronizationPort {
        int calls;
        bool confirm = true;
        bool fail;
        bool synchronize(NodeScope scope_) @safe {
            assert(scope_.tenant == "tenant-a" && scope_.securityDomain == "restricted");
            ++calls;
            if (fail) throw new Exception("unknown outcome");
            return confirm;
        }
    }
}
unittest {
    auto scope_ = NodeScope(NodeId.fromValue("node-1"), "tenant-a", "restricted");
    auto auth = new TestAuthority;
    auto adapter = new TestSync;
    auto edge = new EdgeLifecycle(scope_, auth, adapter);
    assert(edge.state == Connectivity.disconnected);
    assert(edge.syncOnce() == SyncOutcome.blocked);
    edge.recordLink(LinkHealth.healthy);
    assert(edge.state == Connectivity.reconnecting);
    assert(!edge.completeReconnection());
    auth.fail = true;
    assert(!edge.completeReconnection());
    auth.fail = false;
    auth.verified = true;
    assert(edge.completeReconnection());
    assert(edge.syncOnce() == SyncOutcome.denied);
    auth.allow = true;
    auth.fail = true;
    assert(edge.syncOnce() == SyncOutcome.denied);
    auth.fail = false;
    assert(adapter.calls == 0);
    assert(edge.syncOnce() == SyncOutcome.confirmed);
    edge.recordLink(LinkHealth.limited);
    assert(edge.state == Connectivity.degraded && edge.syncOnce() == SyncOutcome.blocked);
    edge.recordLink(LinkHealth.healthy);
    assert(edge.state == Connectivity.reconnecting && edge.syncOnce() == SyncOutcome.blocked);
    assert(edge.completeReconnection());
    adapter.confirm = false;
    assert(edge.syncOnce() == SyncOutcome.indeterminate);
    adapter.fail = true;
    assert(edge.syncOnce() == SyncOutcome.indeterminate);
    edge.recordLink(cast(LinkHealth) 99);
    assert(edge.state == Connectivity.disconnected && edge.syncOnce() == SyncOutcome.blocked);
    assert(adapter.calls == 3);
    auto noPolicy = new EdgeLifecycle(scope_, null, adapter);
    noPolicy.recordLink(LinkHealth.healthy);
    assert(!noPolicy.completeReconnection() && noPolicy.syncOnce() == SyncOutcome.blocked);
    auto invalid = new EdgeLifecycle(NodeScope.init, auth, adapter);
    invalid.recordLink(LinkHealth.healthy);
    assert(!invalid.completeReconnection());
}
