# CI/CD Profiles and Architecture

## Purpose
Define reusable CI/CD profiles for GitHub Pages static SPA projects.

## Current Phase
1. Planning Phase only.
2. Profile selection is finalized before template/script implementation.

## Profile A: Single-Repo Pages
1. Source and deployment are in one repository.
2. Workflow publishes docs output to Pages branch/environment.
3. Best for simple projects and minimal credential complexity.

## Profile B: Dual-Repo Dev Deployment
1. Source repository contains application code and workflows.
2. Dev deployment publishes docs output to a separate dev-hosting repository.
3. Trigger model:
- push to dev branch
- optional manual dispatch
4. Requires cross-repo publish credentials and target repo setup.

## Profile C: Tag-Driven Production Release
1. Release workflow runs on tag push.
2. Release notes are generated/maintained in repository.
3. GitHub release artifact publishing is automated.

## Shared Architecture Requirements
1. Build/validate source output before publish.
2. Environment-specific CNAME handling.
3. Version/caching strategy for SPA assets.
4. Explicit deployment status visibility.
5. Clear rollback path.

## Recommended Adoption Baseline
1. Enable Profile B for dev verification.
2. Enable Profile C for production release governance.
3. Optionally add Profile A for small projects that do not need dual-repo separation.

## Open Decisions
1. Standard secret naming convention for reusable templates.
2. Whether to normalize on one publish action provider.
3. Whether profile mixing is required per project.
