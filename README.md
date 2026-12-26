# Neko Edge Foundation

Transport-independent offline-first lifecycle and synchronization coordination (initial 0.1.0 development baseline).

```sh
dub build --compiler=ldc2
dub test --compiler=ldc2
python3 tools/check_architecture.py
```

UIM Foundation core 0.2.0 supplies typed node identity. Prepare a trusted dependency cache for disconnected builds. The library itself performs no network calls. Starts disconnected; a healthy link leads to reconnecting, not permission to transmit. A fresh verification from the injected authority is required for connected state, then explicit authorization for each sync attempt. Degraded/disconnected/reconnecting states do not invoke the sync adapter. A conservative revision comparison identifies divergent updates without choosing a winner. It assumes verified, scope-local immutable revision identifiers.

No connectivity sensor, durable store, replication engine, offline IAM or network service is provided. Application-specific local persistence and authorization remain mandatory even offline. The runtime must provide timely trusted link observations, serialize callbacks and recheck peer/scope/authorization per record in the actual sync adapter. Reconnection is not security accreditation. No cross-domain transfer, automatic conflict resolution or last-writer-wins. Unknown sync outcomes require reconciliation, not blind retry.

See [ADR-001](docs/adr-001.md), [ecosystem baseline](docs/ecosystem-baseline.md), [NAF](naf.md) and [UML](uml.md).
