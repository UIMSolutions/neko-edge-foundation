# NAF v4-aligned initial architecture notes
- Capability: local operation lifecycle and controlled reconnection.
- Logical: trusted connectivity monitor → lifecycle → authority/sync ports.
- Physical: library resides in the edge application process; no central dependency in core.
- Security: scope-bound operation; link state is not authorization; no offline grant fallback.
- Verification: LDC build, unit tests and dependency direction check. Not a complete NAF product or accreditation.
