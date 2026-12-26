module neko.edge.domain.connectivity;
import uim.foundation.core.datatypes.identifiers.typed : StringId;

alias NodeId = StringId!"NekoEdgeNode";

enum LinkHealth { unavailable, limited, healthy }
enum Connectivity { disconnected, degraded, reconnecting, connected }
enum SyncOutcome { blocked, denied, confirmed, indeterminate }

struct NodeScope {
    NodeId node;
    string tenant;
    string securityDomain;
    bool valid() const @safe {
        return node.isAssigned && tenant.length != 0 && securityDomain.length != 0;
    }
}

/// Pure transition from trusted monitor observations. Healthy link alone never
/// grants connected state after link degradation or loss.
Connectivity observe(Connectivity current, LinkHealth health) @safe pure nothrow {
    if (health == LinkHealth.unavailable) return Connectivity.disconnected;
    if (health == LinkHealth.limited) return Connectivity.degraded;
    if (health != LinkHealth.healthy) return Connectivity.disconnected;
    if (current == Connectivity.connected) return Connectivity.connected;
    return Connectivity.reconnecting;
}
