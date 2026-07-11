# Sync Schema and Test Vectors Appendix

## Purpose
Provide concrete schema examples and deterministic test vectors for implementation and conformance validation.

## Current Phase
1. Planning Phase only.
2. No code changes required by this document.

## Schema Conventions
1. Timestamps use UTC ISO 8601 strings.
2. Revisions are provider tokens represented as strings.
3. Unknown fields must be preserved unless explicitly deprecated.
4. Schema versioning uses integer `schemaVersion`.

## Manifest Schema (Example)
```json
{
  "schemaVersion": 1,
  "appId": "kap",
  "environment": "dev",
  "generatedAt": "2026-07-10T12:00:00.000Z",
  "checkpoint": {
    "cloudRevision": "27",
    "syncRunId": "e3813410-398d-45cc-8153-1a035c6a35ac",
    "syncedAt": "2026-07-10T12:00:00.000Z"
  },
  "storesMeta": {
    "items": {
      "lastUpdate": "2026-07-10T11:58:00.000Z",
      "recordCount": 139,
      "tombstoneCount": 0,
      "contentHash": "8d2a94d0",
      "cloudRevision": "19",
      "cloudUpdatedAt": "2026-07-10T12:00:00.000Z"
    }
  },
  "tombstones": []
}
```

## Store File Schema (Example)
```json
{
  "schemaVersion": 1,
  "storeName": "items",
  "updatedAt": "2026-07-10T12:00:00.000Z",
  "records": [
    {
      "id": "item-001",
      "name": "Flour",
      "updatedAt": "2026-07-10T11:58:00.000Z"
    }
  ]
}
```

## Lease Lock File Schema (Standard Profile)
```json
{
  "schemaVersion": 1,
  "lockOwnerDeviceId": "device-a",
  "lockSyncRunId": "run-123",
  "lockAcquiredAt": "2026-07-10T12:00:00.000Z",
  "lockRenewedAt": "2026-07-10T12:00:45.000Z",
  "lockExpiresAt": "2026-07-10T12:02:00.000Z",
  "lockReason": "manual-sync"
}
```

## Outcome and Reason Code Matrix
| Terminal State | Outcome Value | Reason Code (Example) | User-Facing Category |
|---|---|---|---|
| completed | completed_no_conflicts | none | Success |
| completed | completed_with_user_resolved_conflicts | revision_conflict | Success with conflicts resolved |
| blocked | blocked_conflict_needs_user_action | revision_conflict | Action required |
| blocked | failed_unrecoverable | lock_contended | Blocked, retry later |
| error | failed_unrecoverable | auth_required | Failed, re-link account |
| error | failed_unrecoverable | remote_unavailable | Failed, retry |

## Deterministic Test Vectors

### Vector A: Lock Contention
- Precondition:
1. Active lock owner is Device A, not expired.
- Action:
1. Device B starts Sync Now.
- Expected:
1. Terminal state `blocked`.
2. Outcome `failed_unrecoverable`.
3. Reason code `lock_contended`.
4. No store write attempted by Device B.

### Vector B: Stale Lock Takeover
- Precondition:
1. Lock exists and expired.
- Action:
1. Device B starts Sync Now.
- Expected:
1. Lock takeover compare-and-set succeeds.
2. Device B becomes lock owner.
3. Run proceeds to syncing and terminal completion or conflict path.

### Vector C: User-Resolved Conflict
- Precondition:
1. Same logical record changed on both devices.
- Action:
1. Sync detects conflict and user selects resolution.
- Expected:
1. Terminal state `completed`.
2. Outcome `completed_with_user_resolved_conflicts`.
3. Reason category records conflict path in diagnostics.

### Vector D: Auth Required
- Precondition:
1. Token unavailable or expired and refresh fails.
- Action:
1. User starts Sync Now.
- Expected:
1. Terminal state `error` or `blocked` per state machine policy.
2. Outcome `failed_unrecoverable`.
3. Reason code `auth_required`.
4. Recovery action prompts user to link/sign in.

## Migration and Compatibility Notes
1. Increment `schemaVersion` for breaking field semantics changes.
2. Additive fields are backward-compatible when consumers ignore unknown fields.
3. Providers must document migration behavior for manifest, stores, and lock file independently.

## Cross-References
1. Interface contract: `architecture/github-pages-static-spa/data-sync/sync-interface.md`
2. State machine: `architecture/github-pages-static-spa/data-sync/sync-state-machine.md`
3. Conformance tests: `architecture/github-pages-static-spa/data-sync/conformance-tests.md`
