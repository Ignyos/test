# Data Sync Architecture Documentation

## Purpose
- Define reusable architecture guidance for data sync across projects.
- Separate provider-agnostic interface rules from provider-specific implementation details.
- Keep this documentation planning-oriented and implementation-neutral.

## Current Phase
1. Planning Phase only.
2. No code changes are required by this documentation set.
3. No branch operations are required by this documentation set.

## Architectural Decision (Current)
1. Preferred lock model is a separate lease lock resource, not manifest-embedded lock fields.
2. Reason: this reduces lock churn collisions with manifest updates and improves portability across providers.
3. Manifest-embedded lock fields remain an optional fallback profile for providers that cannot support a separate lock resource.

## Documentation Map

### Interface Layer (Provider-Agnostic)
1. Sync interface contract: `architecture/github-pages-static-spa/data-sync/sync-interface.md`
2. Sync state machine: `architecture/github-pages-static-spa/data-sync/sync-state-machine.md`
3. Observability contract: `architecture/github-pages-static-spa/data-sync/observability-contract.md`
4. Conformance tests: `architecture/github-pages-static-spa/data-sync/conformance-tests.md`
5. Sync schema and test vectors appendix: `architecture/github-pages-static-spa/data-sync/sync-schema-and-test-vectors.md`

### Deployment Profiles
1. GitHub Pages static SPA profile: `architecture/github-pages-static-spa/data-sync/github-pages-deployment-profile.md`

### Provider Layer
1. Google Drive provider architecture: `architecture/github-pages-static-spa/data-sync/providers/google-drive.md`

## Cross-References
1. Free tier v2 design spec: `requirements/google-drive-sync-free-tier-v2/01-design-spec.md`
2. Free tier v2 lessons backdrop: `requirements/google-drive-sync-free-tier-v2/00-lessons-backdrop.md`
3. Existing data contract baseline: `requirements/google-drive-sync-data-contract.md`
4. Two-device forensics protocol: `requirements/google-drive-sync-two-device-forensics-protocol.md`

## Review Workflow
1. Review interface layer first.
2. Review provider layer second.
3. Verify provider rules never violate interface-level invariants.
