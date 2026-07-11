# Sync Observability Contract (Provider-Agnostic)

## Purpose
Define minimum diagnostics, logs, and support artifacts for sync reliability and troubleshooting.

## Current Phase
1. Planning Phase only.
2. No code changes required by this document.

## Required Runtime Diagnostics (User-Facing)
1. Last sync timestamp
2. Last outcome label
3. Pending changes indicator
4. Conflict indicator with resolution path
5. Blocked reason with recovery hint
6. Sync-in-progress indicator with active run feedback

## Required Support Diagnostics (Operator-Facing)
1. syncRunId
2. Device identifier (non-sensitive)
3. Retry count
4. Terminal state
5. Failure reason code
6. Lock status snapshot
7. Manifest revision seen and written
8. Per-store write/read outcome summary
9. Conflict outcome taxonomy value
10. Lock owner and lock expiry at decision time

## Logging Requirements
1. Log run start and run end with syncRunId.
2. Log lock acquire/release attempts.
3. Log lock renew attempts.
3. Log revision conflict detection and resolution path.
4. Log bounded retry decisions.
5. Avoid sensitive token/credential logging.

## Reason Code Minimum Set
1. `auth_required`
2. `offline`
3. `lock_contended`
4. `lock_ownership_lost`
5. `revision_conflict`
6. `remote_unavailable`
7. `timeout`
8. `validation_failed`
9. `unknown`

## Artifact Capture Requirements
1. Settings output snapshot
2. Manifest snapshot
3. Payload/store snapshots
4. Timeline entry with UTC timestamps
5. Lock resource snapshot (standard profile)

## Consistency Requirements
1. User-facing outcome must align with terminal run state.
2. Diagnostic reason code must align with status message category.
3. Per-store failures must be visible when global run is not fully clean.
4. Reported lock contention must include lock expiry context in support diagnostics.

## Open Decisions
1. Minimum retention window for diagnostic history.
2. Whether user-visible diagnostics are always-on or support-mode only.
