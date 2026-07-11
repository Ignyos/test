# Sync Interface Contract (Provider-Agnostic)

## Purpose
Define the provider-agnostic sync contract that all sync providers must implement.

## Scope
- Contract-level behavior only.
- No provider-specific API details.

## Current Phase
1. Planning Phase only.
2. No code changes required by this document.

## Contract Profiles
1. Standard profile (required for new providers): separate lease lock resource.
2. Compatibility profile (fallback only): manifest-embedded lease fields.
3. All providers must document which profile is implemented.

## Core Concepts
1. Sync run
2. Store payload
3. Manifest/index metadata
4. Revision token
5. Conflict outcome
6. Run outcome
7. Lease lock

## Resource Model (Abstract)
1. Manifest resource
2. Store resources (one resource per store)
3. Lease lock resource (standard profile)

## Identifiers
1. `syncRunId` is unique per run attempt.
2. `deviceId` is stable for a device installation and non-sensitive.
3. `revision` is provider-specific compare-and-set token.

## Required Provider Capabilities
1. Read manifest/index metadata
2. Write manifest/index metadata with revision preconditions
3. Read store data with revision metadata
4. Write store data with revision preconditions
5. Return structured error taxonomy
6. Acquire, renew, and release lease lock using revision preconditions

## Required Method Semantics
### Read Manifest
- Inputs: account scope, app scope, environment scope
- Outputs: found flag, manifest payload, revision, updatedAt
- Error modes: auth, network, unavailable remote, invalid payload

### Write Manifest
- Inputs: manifest payload, expected revision (nullable only for create)
- Preconditions: compare-and-set on expected revision
- Outputs: ok flag, new revision, updatedAt
- Error modes: revision conflict, auth, network, invalid payload

### Read Store
- Inputs: store name, account/app/environment scope
- Outputs: found flag, store payload, revision, updatedAt
- Error modes: auth, network, unavailable remote, invalid payload

### Write Store
- Inputs: store name, store payload, expected revision
- Preconditions: compare-and-set on expected revision
- Outputs: ok flag, new revision, updatedAt
- Error modes: revision conflict, auth, network, invalid payload

### Acquire Lease (Standard Profile)
- Inputs: lock request with `deviceId`, `syncRunId`, `requestedTtlSeconds`
- Preconditions: lock absent or expired, enforced by compare-and-set write
- Outputs: lock acquired flag, lock revision, lock metadata
- Error modes: lock contention, auth, network, unavailable remote

### Renew Lease (Standard Profile)
- Inputs: `syncRunId`, lock revision, renewal TTL
- Preconditions: caller owns current lock
- Outputs: ok flag, new lock revision, new lock expiration
- Error modes: lost ownership, revision conflict, auth, network

### Release Lease (Standard Profile)
- Inputs: `syncRunId`, lock revision
- Preconditions: caller owns current lock
- Outputs: ok flag
- Error modes: lost ownership, revision conflict, auth, network

## Global Invariants
1. Manifest/index is authoritative for sync coordination metadata, not record source-of-truth content.
2. Each sync run must have a unique syncRunId.
3. Run outcome must be deterministic for the same local/remote inputs and selected conflict policy.
4. Store-level failures must never be hidden by a global success label.
5. Retries must be bounded and observable.
6. No provider may claim lock ownership without a successful compare-and-set lock write.
7. Lock ownership must be tied to `syncRunId`, not only `deviceId`.

## Locking Contract (Lease-Based)
### Lock Fields (Abstract)
1. lockOwnerDeviceId
2. lockSyncRunId
3. lockAcquiredAt
4. lockExpiresAt
5. lockRenewedAt
6. lockReason (optional)
7. lockVersion (provider revision)

### Preferred Model
1. Lock metadata is stored in a separate lock resource.
2. Manifest writes do not mutate lock fields in this profile.
3. Providers may support compatibility profile only when separate lock resource is not feasible.

### Acquisition Rules
1. Read current lock and revision.
2. Acquire only if lock is empty or expired.
3. Use revision-checked write (compare-and-set semantics).
4. On contention, return structured `lock_contended` reason.

### Release Rules
1. Only current lock owner run may release.
2. Clear lock at normal completion.
3. Expiry enables takeover after timeout.
4. Lock release failure must not be reported as run success without warning.

### Timeout and Takeover Rules
1. Default lock TTL is 120 seconds (subject to provider tuning).
2. Renewal cadence should occur before half TTL elapsed.
3. Stale takeover requires lock expiration and compare-and-set success.
4. User-visible messaging must distinguish active contention from stale takeover.

## Conflict Outcome Taxonomy
1. completed_no_conflicts
2. completed_with_user_resolved_conflicts
3. blocked_conflict_needs_user_action
4. failed_unrecoverable

## Run Outcome Rules
1. `completed_no_conflicts` means no unresolved conflicts and no store failures.
2. `completed_with_user_resolved_conflicts` is valid success with explicit conflict participation.
3. `blocked_conflict_needs_user_action` is non-success and requires user decision.
4. `failed_unrecoverable` is non-success and includes machine-readable failure reason.

## Error Taxonomy (Abstract)
1. Authentication/authorization
2. Network/unavailable remote
3. Revision conflict
4. Validation/data contract violation
5. Timeout
6. Unknown/unclassified
7. Lock contention
8. Lock ownership lost

## Open Decisions
1. Whether default lock TTL 120 seconds is accepted across all providers.
2. Required minimum diagnostics payload fields for end-user view.
3. Whether pull-only/push-only belongs in core interface.
