# Sync Conformance Tests (Provider-Agnostic)

## Purpose
Define reusable conformance scenarios for any provider implementation.

## Current Phase
1. Planning Phase only.
2. No code changes required by this document.

## Baseline Requirements
1. Two devices linked to same account scope.
2. Clean verified baseline before controlled mutation.
3. Shared provider snapshot capture enabled.
4. Stable build/version parity confirmed across devices.

## Core Test Scenarios
### Scenario 1: Clean Baseline Sync
- Steps:
1. Capture baseline manifest, stores, and lock resource.
2. Run Sync Now on Device A with no new local mutations.
3. Capture post-run manifest and lock resource.
- Expected outcomes:
1. Terminal outcome `completed_no_conflicts`.
2. No unexpected store changes.
3. Lock acquired and released by same `syncRunId`.
- Evidence to capture:
1. Settings status text and diagnostics.
2. Manifest before/after snapshot.
3. Lock resource before/after snapshot.

### Scenario 2: Single-Store Controlled Mutation
- Steps:
1. Mutate one record in one store on Device B.
2. Run Sync Now on Device B.
3. Run Sync Now on Device A.
4. Compare store content and revisions.
- Expected outcomes:
1. Changed store converges across devices after explicit sync sequence.
2. Unchanged stores remain stable except expected metadata movement.
3. Terminal outcomes match actual conflict/resolution path.
- Evidence to capture:
1. Device status snapshots.
2. Store file snapshots and revisions.
3. Manifest and lock snapshots.

### Scenario 3: Lock Contention
- Steps:
1. Start Sync Now on Device A and hold run in progress.
2. Trigger Sync Now on Device B during active lock window.
3. Capture Device B blocked response.
- Expected outcomes:
1. Device B enters blocked state with `lock_contended` reason.
2. Device B does not write stores while lock is active.
3. Lock owner remains Device A `syncRunId`.
- Evidence to capture:
1. Device A and B status text.
2. Lock snapshot showing owner and expiry.
3. No-op write verification on Device B.

### Scenario 4: Stale Lock Takeover
- Steps:
1. Simulate lock owner failure without release.
2. Wait until lock expiry.
3. Trigger Sync Now on second device.
- Expected outcomes:
1. Takeover occurs only after expiry.
2. New owner `syncRunId` acquires lock via compare-and-set.
3. Run completes with explicit takeover diagnostics.
- Evidence to capture:
1. Lock timeline snapshots.
2. Diagnostics reason history.
3. Terminal run outcome and store/manifest snapshots.

### Scenario 5: Revision Conflict Handling
- Steps:
1. Create concurrent edits on both devices for same logical record.
2. Execute sync from one device, then the other.
3. Resolve conflict per selected mode.
- Expected outcomes:
1. Conflict maps to approved taxonomy values.
2. User-resolved flow maps to `completed_with_user_resolved_conflicts`.
3. Unresolved conflict maps to `blocked_conflict_needs_user_action`.
- Evidence to capture:
1. Conflict prompt/status snapshots.
2. Final record values and revisions.
3. Diagnostics reason and outcome values.

### Scenario 6: Network/Remote Unavailable
- Steps:
1. Disconnect network or force provider unavailability.
2. Trigger Sync Now.
3. Restore network and retry.
- Expected outcomes:
1. First run enters blocked or error with correct reason code.
2. Retry path remains bounded and observable.
3. Recovery run returns consistent terminal outcome.
- Evidence to capture:
1. Status and reason codes for both runs.
2. Retry count and timings.
3. Manifest/store snapshots after recovery.

## Required Assertions
1. Terminal state and last outcome label alignment.
2. Conflict taxonomy alignment.
3. Lock lifecycle correctness.
4. Per-store failure visibility.
5. Retry boundedness.
6. Lock owner identity always matches `syncRunId` that performed writes.
7. No successful outcome reported with unresolved store-level failure.

## Evidence Format
1. Timestamped folder per run
2. Device A and Device B snapshots
3. Provider snapshot pack
4. Timeline and environment notes
5. Lock snapshots for contention/takeover scenarios

## Cross-Reference
- Forensics baseline protocol: `requirements/google-drive-sync-two-device-forensics-protocol.md`
