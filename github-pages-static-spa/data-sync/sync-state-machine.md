# Sync State Machine (Provider-Agnostic)

## Purpose
Define required sync states, transitions, and guard conditions independent of provider.

## Current Phase
1. Planning Phase only.
2. No code changes required by this document.

## State Definitions
1. idle
2. pending
3. syncing
4. completed
5. blocked
6. conflict
7. error

## Entry Conditions
### idle
- No pending local changes and no active sync run.

### pending
- Local mutation detected since last successful sync outcome.

### syncing
- User initiated sync run and lease lock acquired by current `syncRunId`.

### completed
- Terminal run outcome is `completed_no_conflicts` or `completed_with_user_resolved_conflicts`.

### blocked
- Preconditions failed before completion, including auth/offline/lock contention.

### conflict
- Conflict detected that requires user decision before run can complete.

### error
- Unrecoverable failure occurred after bounded retries.

## Required Transitions
1. idle -> pending
2. pending -> syncing
3. syncing -> completed
4. syncing -> blocked
5. syncing -> conflict
6. syncing -> error
7. completed -> idle or pending
8. blocked -> pending or syncing
9. conflict -> syncing or pending
10. error -> pending or syncing

## Transition Triggers
1. `idle -> pending`: local write or tombstone mutation.
2. `pending -> syncing`: user action `Sync Now` accepted.
3. `syncing -> blocked`: lock contention, auth failure, offline, provider unavailable.
4. `syncing -> conflict`: detected unresolved revision/content conflict requiring input.
5. `syncing -> completed`: all required writes and manifest update completed with consistent outcome.
6. `syncing -> error`: unrecoverable terminal failure after bounded retry policy.

## Guard Conditions
1. Account link present
2. Connectivity available
3. Lock acquisition success or valid takeover
4. Revision preconditions satisfied
5. Conflict mode and user action availability

## Blocked Reason Codes
1. `blocked_auth_required`
2. `blocked_offline`
3. `blocked_lock_contended`
4. `blocked_remote_unavailable`
5. `blocked_configuration_invalid`

## UX Mapping Requirements
1. Every state maps to explicit user-visible status text.
2. Every non-success state maps to a recovery action.
3. State transitions must update timestamped outcome metadata.
4. `blocked_lock_contended` must present retry guidance and stale-lock takeover policy.

## State/Outcome Consistency Rules
1. A conflict-aware completion must not be mislabeled as clean completion.
2. Blocked and error states must carry reason codes.
3. Last outcome must match the terminal state of the run.
4. `completed_with_user_resolved_conflicts` must never map to blocked or error state.

## Open Decisions
1. Whether queued-click behavior is reflected as sub-state.
2. Whether timeout is represented as blocked or error terminal state.
