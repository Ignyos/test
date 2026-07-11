# Current State Inventory (KAP)

## Purpose
Capture confirmed current CI/CD mechanics from this repository as reusable input.

## Current Phase
1. Planning Phase only.
2. This inventory is reference input for template extraction.

## Workflows
1. Dev deploy workflow: .github/workflows/deploy-dev-pages.yml
- Trigger: push to dev and manual dispatch.
- Behavior: validates docs output, writes dev CNAME, publishes docs to external repo root.
- Action: peaceiris/actions-gh-pages with force_orphan true.
- Secrets used:
  - DEV_PAGES_TOKEN
  - DEV_PAGES_REPO

2. Release workflow: .github/workflows/release.yml
- Trigger: push tag.
- Behavior: creates GitHub release from RELEASE_NOTES.md.
- Permission: contents write.

## Local Scripts
1. build.ps1
- Validates deployment source docs exists.

2. dev-publish.ps1
- Requires branch dev by default.
- Optional build skip and no-push mode.
- Updates asset version query stamps and service-worker cache name.
- Commits and pushes to trigger dev deployment workflow.

3. release.ps1
- Main-branch oriented release flow with test mode on non-main branches.
- Generates release diff artifact under release folder.
- Copies release notes prompt to clipboard.
- Commits release notes and tags timestamped release.
- Pushes branch and tag unless NoPush is set.

## VS Code Launch Profile Integration
1. .vscode/launch.json includes script launch configurations for clean/release/dev-publish.

## Reuse Classification
1. Generic and reusable:
- Workflow trigger patterns.
- Docs-as-publish-source pattern.
- Script structure and preflight checks.

2. Parameterize for reuse:
- Branch names.
- Target repo and token names.
- Domain/CNAME values.
- Release tagging conventions.

3. Project-specific by default:
- Hardcoded dev CNAME value.
- Current secret variable names.
- Current release notes prompt wording.
