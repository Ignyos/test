# Google Drive Provider Architecture

## Purpose
Define how the Google Drive provider adheres to the provider-agnostic sync interface and constraints.

## Current Phase
1. Planning Phase only.
2. No code changes required by this document.

## Provider Scope
1. Manifest file strategy
2. Per-store file strategy
3. Google revision and update metadata mapping
4. Google-specific error mapping

## Selected Lock Model
1. Use separate lock file lease model (standard profile).
2. Do not embed lock ownership fields in manifest for normal operation.
3. Manifest-embedded lock fields are fallback-only and not recommended default.

## Provider Mapping to Interface
### Manifest Read/Write
- Google file(s): one manifest file per `(appId, environment, accountScope)`
- Revision mapping: Google file `version` (or equivalent revision token) mapped to interface `revision`
- Error mapping: 401/403 auth, 404 not found, 409/412 revision conflict, 429/5xx unavailable/timeout class

### Store Read/Write
- Google file(s): one store file per store name per `(appId, environment, accountScope)`
- Revision mapping: store file `version` mapped to interface `revision`
- Error mapping: same mapping classes as manifest operations

### Lease Lock Read/Write
- Google file(s): one lock file per `(appId, environment, accountScope)`
- Revision mapping: lock file `version` mapped to interface lock revision
- Error mapping: compare-and-set failure mapped to `lock_contended` or `lock_ownership_lost`

## Manifest + Per-Store Strategy
### Strengths
1. Conflict locality
2. Store-level retries
3. Better forensic granularity

### Risks
1. Write amplification
2. Inter-file consistency gap
3. Revision drift under multi-device writes

### Mitigations
1. Lease lock reduces concurrent multi-device write contention.
2. Compare-and-set writes prevent silent overwrite.
3. Terminal outcome taxonomy avoids reporting ambiguous success.

## Lease Lock Design (Google Lock File)
### Lock File Name Pattern
1. `lock__{appId}__{environment}__{accountKey}.json`

### Lock File Payload Fields
1. `lockOwnerDeviceId`
2. `lockSyncRunId`
3. `lockAcquiredAt` (UTC ISO 8601)
4. `lockExpiresAt` (UTC ISO 8601)
5. `lockRenewedAt` (UTC ISO 8601)
6. `lockReason` (optional)
7. `schemaVersion`

### Default Timing
1. Lock TTL: 120 seconds
2. Renewal cadence: every 45 seconds during active run
3. Stale takeover: allowed only after `lockExpiresAt`

### Acquire Flow
1. Read lock file and lock revision.
2. If lock missing, create lock file with caller ownership.
3. If lock present and not expired, return `lock_contended`.
4. If lock expired, attempt compare-and-set takeover write.
5. On compare-and-set failure, return `lock_contended`.

### Release Flow
1. Lock owner writes empty lock payload or deletes lock file using compare-and-set.
2. If release compare-and-set fails, report lock release warning in diagnostics.
3. On abnormal termination, expiry-based takeover is allowed.

### User Messaging Guidance
1. "Sync in progress on another device" when active lock exists.
2. "Try again" for non-expired contention.
3. "Taking over stale sync lock" only after configured expiry.

## Manifest Responsibilities
1. Coordinate store revision metadata and sync checkpoint metadata.
2. Track per-store cloud revision and cloud-updated timestamps.
3. Do not serve as lock owner authority in standard profile.

## Conflict and Outcome Mapping
1. Map provider revision conflicts to interface taxonomy outcomes.
2. Distinguish user-resolved conflict completion from blocked conflict state.
3. Ensure status text and diagnostics agree with provider result.

### Example Mapping
1. Store write compare-and-set conflict with user resolution available -> `blocked_conflict_needs_user_action`
2. Store write conflict resolved through user decision in current run -> `completed_with_user_resolved_conflicts`
3. Auth failure -> `failed_unrecoverable` with `auth_required`

## Provider-Specific Observability Additions
1. Google file IDs used per run
2. Manifest revision before/after write
3. Store file revision before/after write
4. Lock file revision before/after acquire, renew, and release

## Open Decisions
1. Whether lock file should be cleared or deleted on release.
2. Whether lock renewal cadence should be adaptive for slow networks.
3. Whether provider should support partial store commit reporting in UX.
