# GitHub Setup Checklist

## Purpose
Define required manual and scripted setup for CI/CD profile adoption.

## Current Phase
1. Planning Phase only.
2. Checklist execution is deferred to implementation phase.

## Setup Areas
1. Source repository setup
2. Target dev-hosting repository setup (dual-repo profile)
3. GitHub secrets and environment configuration
4. Pages and domain configuration

## Manual Setup (Security-Sensitive)
1. Create and manage publish credentials/token with least privilege.
2. Configure source repository secrets.
3. Configure target repository Pages settings.
4. Configure custom domain and DNS for dev/prod domains.

## Script-Assisted Setup
1. Generate workflow and script files from templates.
2. Apply parameter values (branch names, repo names, domain names).
3. Validate required files and references.
4. Run preflight checks before first publish.
5. Initialize or switch repository branches to match the chosen prod/dev names.
6. Create a bare README.md when the repository does not already have one.

## Minimum Required Inputs
1. Source repository full name.
2. Dev target repository full name, only needed when the separate dev repo pages workflow is enabled and suggested from the source repo as `<owner>/<repo>-dev` when applicable.
3. Branch names for dev and release flows.
4. Dev and prod CNAME values.
5. Secret names for publish authentication.

## Required Secrets (Dual-Repo Profile)
1. DEV_PAGES_TOKEN
	- Value: PAT used by the workflow to push to the dev target repo.
	- Minimum access: Contents: Read and write on the target dev repo.
	- Org repos: complete required SSO or organization token authorization.
2. DEV_PAGES_REPO
	- Value format: owner/repo (example: Ignyos/test-dev).
	- Must point to the target dev-hosting repository.

## Verification Checklist
1. Dev push triggers dev workflow.
2. Dev workflow publishes docs output to target repo root.
3. Dev CNAME is correctly written and served.
4. Tag push triggers release workflow.
5. Release notes are included in release artifact.

## Open Decisions
1. Standardize secret names or allow project-local alias mapping.
2. Use fine-grained PAT or GitHub App strategy as default.
