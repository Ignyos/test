# Validation and Operations Runbook

## Purpose
Define validation gates, ongoing operations, and incident response guidance.

## Current Phase
1. Planning Phase only.
2. Operational execution starts after implementation kickoff approval.

## Validation Gates
1. Local gate
- Script validation and build verification.

2. CI gate
- Workflow syntax, trigger behavior, and publish readiness.

3. Deployment gate
- Confirm published artifact integrity and domain mapping.

4. Post-deploy gate
- Confirm version visibility and cache freshness.

## Operational Checks
1. Daily/weekly workflow run health review.
2. Secret expiration and permission review.
3. Domain/CNAME and DNS verification.
4. Release notes completeness check.

## Incident Response
1. Dev deployment failed
- Check source workflow run logs.
- Check token/repo secret validity.
- Check target repo permissions.

2. Deployment succeeded but stale app served
- Verify asset version stamps.
- Verify service worker cache version change.
- Verify browser refresh/update path.

3. Release tag created but release artifact missing
- Verify release workflow permissions.
- Verify RELEASE_NOTES.md content path.

## Rollback Approach
1. Re-publish last known good docs artifact.
2. Revert broken workflow/script change in source repo.
3. Re-run validation gates.

## Open Decisions
1. Required SLO/SLA expectations for dev deploy latency.
2. Alerting model for failed workflows.
