# Lifecycle
```mermaid
stateDiagram-v2
[*] --> disconnected
disconnected --> reconnecting: healthy
degraded --> reconnecting: healthy
reconnecting --> connected: verified
connected --> degraded: limited
connected --> disconnected: unavailable
reconnecting --> disconnected: unavailable
reconnecting --> degraded: limited
disconnected --> degraded: limited
degraded --> disconnected: unavailable
```
Only connected with a current positive authorization may invoke SynchronizationPort.
