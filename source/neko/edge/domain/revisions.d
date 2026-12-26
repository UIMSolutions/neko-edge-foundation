module neko.edge.domain.revisions;

/// Compare immutable, scope-local revision identifiers from a durable store.
/// Empty means unknown (not a deletion); deletions need explicit revisions.
/// No payload merge and no implicit last-writer-wins.
enum RevisionDecision { unknown, unchanged, localOnly, remoteOnly, conflict }

RevisionDecision compareRevisions(string base, string local, string remote) @safe pure nothrow {
    if (!base.length || !local.length || !remote.length) return RevisionDecision.unknown;
    if (local == remote) return RevisionDecision.unchanged;
    if (base == remote) return RevisionDecision.localOnly;
    if (base == local) return RevisionDecision.remoteOnly;
    return RevisionDecision.conflict;
}
@safe unittest {
    assert(compareRevisions("a", "a", "a") == RevisionDecision.unchanged);
    assert(compareRevisions("a", "b", "b") == RevisionDecision.unchanged);
    assert(compareRevisions("a", "b", "a") == RevisionDecision.localOnly);
    assert(compareRevisions("a", "a", "b") == RevisionDecision.remoteOnly);
    assert(compareRevisions("a", "b", "c") == RevisionDecision.conflict);
    assert(compareRevisions("", "b", "c") == RevisionDecision.unknown);
    assert(compareRevisions("a", "", "") == RevisionDecision.unknown);
}
